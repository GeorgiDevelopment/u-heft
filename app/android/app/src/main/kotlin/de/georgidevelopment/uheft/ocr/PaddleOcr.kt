package de.georgidevelopment.uheft.ocr

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import java.nio.FloatBuffer
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin

/**
 * Texterkennung mit PaddleOCR PP-OCRv5 (Apache 2.0) über ONNX Runtime (MIT):
 * Textzeilen finden (DBNet) und lesen (CTC, lateinisches Modell mit Umlauten).
 * Läuft vollständig auf dem Gerät – keine Cloud, keine Google-Dienste.
 *
 * Bewusst ohne OpenCV. Zeilen sind meist achsenparallel, weil die Seite vor der Erkennung
 * zugeschnitten und entzerrt wird. Schräge Texte (Stempel, schief eingeklebte Etiketten) bekommen
 * einen gedrehten Rahmen: Der Winkel folgt aus dem Zeilenprofil der Fläche, gelesen wird ein
 * geradegedrehter Ausschnitt. Stempelfarbe wird in einem zweiten Durchgang ausgeblendet.
 */
class PaddleOcr(private val context: Context) : AutoCloseable {
    private val env = OrtEnvironment.getEnvironment()
    private var detSession: OrtSession? = null
    private var recSession: OrtSession? = null
    private val det get() = detSession ?: session("ocr/det.onnx").also { detSession = it }
    private val rec get() = recSession ?: session("ocr/rec.onnx").also { recSession = it }

    /** CTC-Alphabet: Index 0 = Leerzeichen-Platzhalter (blank), danach Wörterbuch und Leerzeichen. */
    private val chars by lazy {
        listOf("") + context.assets.open("ocr/dict.txt").bufferedReader(Charsets.UTF_8).readLines() + " "
    }

    data class Box(val left: Float, val top: Float, val right: Float, val bottom: Float)

    /**
     * [rotated]: der Rahmen ist gedreht oder die Zeile stand auf dem Kopf – dann gibt es keine
     * Wörter mit Position, und [box] ist nur das umschließende Rechteck.
     */
    data class Line(
        val text: String,
        val box: Box,
        val confidence: Float,
        val words: List<Pair<String, Box>>,
        val rotated: Boolean = false,
    )

    /** Gefundene Textfläche: [corners] (oben links, oben rechts, unten rechts, unten links) nur bei gedrehtem Rahmen. */
    private class TextBox(val box: Box, val corners: FloatArray?)

    fun recognize(bitmap: Bitmap): List<Line> {
        val first = readAll(bitmap)
        // Stempel liegen oft über dem Text. Ohne ihre Farbe wird der Text darunter lesbar (zweiter
        // Durchgang), und allein in Stempelfarbe liest sich der Stempel selbst besser (dritter).
        val split = InkFilter.split(bitmap) ?: return first
        try {
            val withoutStamps = readAll(split.without)
            val stampsOnly = readAll(split.only)
            return merge(merge(first, withoutStamps), stampsOnly)
        } finally {
            split.without.recycle()
            split.only.recycle()
        }
    }

    private fun readAll(bitmap: Bitmap): List<Line> = detect(bitmap).mapNotNull { read(bitmap, it) }

    /**
     * Zeilen des zweiten Durchgangs ersetzen überlappende des ersten, wenn sie sicherer gelesen
     * wurden; alles andere bleibt (so bleibt der Stempeltext selbst erhalten).
     */
    private fun merge(first: List<Line>, second: List<Line>): List<Line> {
        val result = first.toMutableList()
        for (line in second) {
            val hit = result.filter { overlap(it.box, line.box) >= MERGE_OVERLAP }
            if (hit.isEmpty()) {
                result.add(line)
            } else if (line.confidence > hit.maxOf { it.confidence } + 0.02f) {
                result.removeAll(hit.toSet())
                result.add(line)
            }
        }
        return result
    }

    /**
     * Überlappung zweier Rechtecke (Schnitt durch Vereinigung): Das umschließende Rechteck einer
     * schrägen Stempelzeile deckt benachbarte gerade Zeilen zum Teil ab – das gilt nicht als dieselbe Zeile.
     */
    private fun overlap(a: Box, b: Box): Float {
        val w = min(a.right, b.right) - max(a.left, b.left)
        val h = min(a.bottom, b.bottom) - max(a.top, b.top)
        if (w <= 0 || h <= 0) return 0f
        val inter = w * h
        val union = (a.right - a.left) * (a.bottom - a.top) + (b.right - b.left) * (b.bottom - b.top) - inter
        return if (union <= 0) 0f else inter / union
    }

    // --- Detektion ---------------------------------------------------------

    private fun detect(bitmap: Bitmap): List<TextBox> {
        val w = bitmap.width
        val h = bitmap.height
        val scale = DET_SIDE.toFloat() / max(w, h)
        val nw = max(32, (w * scale / 32).roundToInt() * 32)
        val nh = max(32, (h * scale / 32).roundToInt() * 32)
        val scaled = Bitmap.createScaledBitmap(bitmap, nw, nh, true)
        val pixels = IntArray(nw * nh)
        scaled.getPixels(pixels, 0, nw, 0, 0, nw, nh)
        if (scaled != bitmap) scaled.recycle()

        // PaddleOCR arbeitet mit BGR und ImageNet-Normierung.
        val input = FloatBuffer.allocate(3 * nw * nh)
        val plane = nw * nh
        for (i in 0 until plane) {
            val p = pixels[i]
            input.put(i, ((p and 0xFF) / 255f - 0.485f) / 0.229f)
            input.put(plane + i, ((p shr 8 and 0xFF) / 255f - 0.456f) / 0.224f)
            input.put(2 * plane + i, ((p shr 16 and 0xFF) / 255f - 0.406f) / 0.225f)
        }
        val prob = OnnxTensor.createTensor(env, input, longArrayOf(1, 3, nh.toLong(), nw.toLong())).use { tensor ->
            det.run(mapOf(det.inputNames.first() to tensor)).use { out ->
                val fb = (out[0] as OnnxTensor).floatBuffer
                FloatArray(fb.remaining()).also { fb.get(it) }
            }
        }

        // Zusammenhängende Flächen über der Schwelle → Textzeilen. `order` nimmt die
        // Pixel jeder Fläche nacheinander auf (dient zugleich als BFS-Warteschlange).
        val seen = BooleanArray(plane)
        val order = IntArray(plane)
        var pos = 0
        val comps = mutableListOf<Component>()
        for (start in 0 until plane) {
            if (seen[start] || prob[start] <= THRESH) continue
            val begin = pos
            var head = pos
            order[pos++] = start
            seen[start] = true
            var minX = nw
            var minY = nh
            var maxX = 0
            var maxY = 0
            var sum = 0f
            while (head < pos) {
                val i = order[head++]
                val x = i % nw
                val y = i / nw
                sum += prob[i]
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
                if (x > 0 && !seen[i - 1] && prob[i - 1] > THRESH) { seen[i - 1] = true; order[pos++] = i - 1 }
                if (x < nw - 1 && !seen[i + 1] && prob[i + 1] > THRESH) { seen[i + 1] = true; order[pos++] = i + 1 }
                if (y > 0 && !seen[i - nw] && prob[i - nw] > THRESH) { seen[i - nw] = true; order[pos++] = i - nw }
                if (y < nh - 1 && !seen[i + nw] && prob[i + nw] > THRESH) { seen[i + nw] = true; order[pos++] = i + nw }
            }
            comps.add(Component(minX, minY, maxX, maxY, begin, pos, sum))
        }

        val fx = w.toFloat() / nw
        val fy = h.toFloat() / nh
        val boxes = mutableListOf<TextBox>()

        // Je Fläche: Neigung der Schrift, Maße im gedrehten Raster. Gerade Zeilen (|Winkel| ≤ 2°)
        // bleiben achsenparallel.
        val frames = comps.map { Frame.of(it, order, nw) }
        fun add(frame: Frame, uMin: Float, uMax: Float, vMin: Float, vMax: Float, score: Float, count: Int) {
            val bw = uMax - uMin + 1
            val bh = vMax - vMin + 1
            if (min(bw, bh) < MIN_SIZE || score / count < BOX_THRESH) return
            // Die Karte markiert nur den Kern der Schrift – Rahmen wie PaddleOCR vergrößern.
            val d = bw * bh * UNCLIP / (2f * (bw + bh))
            val u0 = uMin - d
            val u1 = uMax + 1 + d
            val v0 = vMin - d
            val v1 = vMax + 1 + d
            val corners = floatArrayOf(
                *frame.point(u0, v0, fx, fy), *frame.point(u1, v0, fx, fy),
                *frame.point(u1, v1, fx, fy), *frame.point(u0, v1, fx, fy),
            )
            val xs = corners.filterIndexed { i, _ -> i % 2 == 0 }
            val ys = corners.filterIndexed { i, _ -> i % 2 == 1 }
            val box = Box(max(0f, xs.min()), max(0f, ys.min()), min(w.toFloat(), xs.max()), min(h.toFloat(), ys.max()))
            boxes.add(TextBox(box, if (frame.degrees == 0) null else corners))
        }

        // Stempel, Handschrift oder Linien verbinden manchmal mehrere Zeilen zu einer
        // Fläche. Deutlich zu hohe Flächen werden am Zeilenprofil wieder getrennt.
        val heights = comps.indices.filter { comps[it].score / comps[it].count >= BOX_THRESH }
            .map { frames[it].vMax - frames[it].vMin + 1 }.sorted()
        val lineHeight = if (heights.isEmpty()) 0f else heights[heights.size / 2]
        for ((n, c) in comps.withIndex()) {
            val f = frames[n]
            val bh = f.vMax - f.vMin + 1
            val bands = if (lineHeight > 0 && bh > SPLIT_FACTOR * lineHeight) bands(c, f, order, nw) else emptyList()
            if (bands.size < 2) {
                add(f, f.uMin, f.uMax, f.vMin, f.vMax, c.score, c.count)
                continue
            }
            for ((top, bottom) in bands) {
                var uMin = Float.MAX_VALUE
                var uMax = -Float.MAX_VALUE
                var score = 0f
                var count = 0
                for (k in c.begin until c.end) {
                    val i = order[k]
                    val v = f.v(i % nw, i / nw)
                    if (v < top || v >= bottom + 1) continue
                    val u = f.u(i % nw, i / nw)
                    uMin = min(uMin, u); uMax = max(uMax, u)
                    score += prob[i]
                    count++
                }
                if (count > 0) add(f, uMin, uMax, top, bottom, score, count)
            }
        }
        return boxes
    }

    private class Component(
        val minX: Int,
        val minY: Int,
        val maxX: Int,
        val maxY: Int,
        val begin: Int,
        val end: Int,
        val score: Float,
    ) {
        val count get() = end - begin
    }

    /**
     * Raster einer Fläche, um [degrees] gegen die Waagerechte gedreht (Mittelpunkt = Mitte des
     * Umschlagrechtecks): `u` läuft entlang der Schrift, `v` quer dazu. Maße in Pixeln der Karte.
     */
    private class Frame(val cx: Float, val cy: Float, val degrees: Int) {
        private val cs = cos(Math.toRadians(degrees.toDouble())).toFloat()
        private val sn = sin(Math.toRadians(degrees.toDouble())).toFloat()
        var uMin = 0f
        var uMax = 0f
        var vMin = 0f
        var vMax = 0f

        fun u(x: Int, y: Int) = floor((x - cx) * cs + (y - cy) * sn)
        fun v(x: Int, y: Int) = floor((y - cy) * cs - (x - cx) * sn)

        /** Punkt (u, v) des Rasters → Pixel der Karte, skaliert auf das Bild. */
        fun point(u: Float, v: Float, fx: Float, fy: Float) =
            floatArrayOf((cx + u * cs - v * sn) * fx, (cy + u * sn + v * cs) * fy)

        companion object {
            fun of(c: Component, order: IntArray, nw: Int): Frame {
                val cx = (c.minX + c.maxX) / 2f
                val cy = (c.minY + c.maxY) / 2f
                val straight = measured(Frame(cx, cy, 0), c, order, nw)
                val degrees = skew(c, order, nw, cx, cy)
                if (degrees == 0) return straight
                // Gedreht nur, wenn die Pixel das gedrehte Rechteck deutlich besser füllen: Eine
                // schräge Zeile oder ein Stempelblock tun das, ein Gemisch aus gerader Schrift und
                // schrägem Hintergrundtext (Wasserzeichen) nicht.
                val tilted = measured(Frame(cx, cy, degrees), c, order, nw)
                val fill = c.count / ((tilted.uMax - tilted.uMin + 1) * (tilted.vMax - tilted.vMin + 1))
                val fillStraight = c.count / ((straight.uMax - straight.uMin + 1) * (straight.vMax - straight.vMin + 1))
                return if (fill >= MIN_TILT_FILL && fill >= fillStraight * TILT_FILL_GAIN) tilted else straight
            }

            private fun measured(frame: Frame, c: Component, order: IntArray, nw: Int): Frame {
                frame.uMin = Float.MAX_VALUE
                frame.vMin = Float.MAX_VALUE
                frame.uMax = -Float.MAX_VALUE
                frame.vMax = -Float.MAX_VALUE
                for (k in c.begin until c.end) {
                    val i = order[k]
                    val u = frame.u(i % nw, i / nw)
                    val v = frame.v(i % nw, i / nw)
                    frame.uMin = min(frame.uMin, u); frame.uMax = max(frame.uMax, u)
                    frame.vMin = min(frame.vMin, v); frame.vMax = max(frame.vMax, v)
                }
                return frame
            }

            /**
             * Neigung der Schrift in ganzen Grad (−90 … 89): Bei richtigem Winkel fallen die Pixel
             * in wenige Querstreifen, die Summe der quadrierten Streifenzahlen ist am größten.
             * Gerade oder unklare Flächen liefern 0.
             */
            private fun skew(c: Component, order: IntArray, nw: Int, cx: Float, cy: Float): Int {
                if (c.count < MIN_SKEW_PIXELS) return 0
                val hist = IntArray((c.maxX - c.minX + c.maxY - c.minY) + 4)
                val half = hist.size / 2f
                val step = max(1, c.count / 6000)
                fun score(deg: Int): Long {
                    hist.fill(0)
                    val r = Math.toRadians(deg.toDouble())
                    val cs = cos(r).toFloat()
                    val sn = sin(r).toFloat()
                    var k = c.begin
                    while (k < c.end) {
                        val i = order[k]
                        val v = ((i / nw) - cy) * cs - ((i % nw) - cx) * sn
                        hist[(v + half).toInt().coerceIn(0, hist.size - 1)]++
                        k += step
                    }
                    var sum = 0L
                    for (n in hist) sum += n.toLong() * n
                    return sum
                }
                val straight = score(0)
                var best = 0
                var bestScore = straight
                var d = -90
                while (d < 90) {
                    val s = score(d)
                    if (s > bestScore) { bestScore = s; best = d }
                    d += 3
                }
                for (d2 in best - 2..best + 2) {
                    val s = score(d2)
                    if (s > bestScore) { bestScore = s; best = d2 }
                }
                if (abs(best) <= 2 || bestScore < straight * SKEW_GAIN) return 0
                return when {
                    best >= 90 -> best - 180
                    best < -90 -> best + 180
                    else -> best
                }
            }
        }
    }

    /** Zeilenbänder einer Fläche (Streifen quer zur Schrift, in denen genug Pixel liegen): `v`-Bereiche. */
    private fun bands(c: Component, f: Frame, order: IntArray, nw: Int): List<Pair<Float, Float>> {
        val first = f.vMin.toInt()
        val rows = IntArray((f.vMax - f.vMin).toInt() + 1)
        for (k in c.begin until c.end) {
            val i = order[k]
            rows[(f.v(i % nw, i / nw) - first).toInt().coerceIn(0, rows.size - 1)]++
        }
        val limit = (rows.max() * 0.15f).toInt()
        val bands = mutableListOf<Pair<Float, Float>>()
        var start = -1
        for (r in 0..rows.size) {
            val filled = r < rows.size && rows[r] > limit
            if (filled && start < 0) start = r
            if (!filled && start >= 0) {
                bands.add((first + start).toFloat() to (first + r - 1).toFloat())
                start = -1
            }
        }
        return bands
    }

    // --- Erkennung ---------------------------------------------------------

    /** Ausschnitt auf Erkennungshöhe skaliert; gedrehte Rahmen werden dabei geradegedreht. */
    private fun crop(bitmap: Bitmap, tb: TextBox): Bitmap? {
        val corners = tb.corners
        if (corners != null) {
            val len = hypot(corners[2] - corners[0], corners[3] - corners[1])
            val thick = hypot(corners[6] - corners[0], corners[7] - corners[1])
            if (len < 4 || thick < 4) return null
            val width = (REC_HEIGHT * len / thick).roundToInt().coerceIn(16, REC_MAX_WIDTH)
            val out = Bitmap.createBitmap(width, REC_HEIGHT, Bitmap.Config.ARGB_8888)
            val matrix = Matrix()
            val dst = floatArrayOf(0f, 0f, width.toFloat(), 0f, width.toFloat(), REC_HEIGHT.toFloat(), 0f, REC_HEIGHT.toFloat())
            if (!matrix.setPolyToPoly(corners, 0, dst, 0, 4)) return null
            Canvas(out).apply {
                drawColor(Color.WHITE)
                drawBitmap(bitmap, matrix, Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG))
            }
            return out
        }
        val box = tb.box
        val l = box.left.toInt()
        val t = box.top.toInt()
        val cw = box.right.toInt() - l
        val ch = box.bottom.toInt() - t
        if (cw < 4 || ch < 4) return null
        val width = (REC_HEIGHT * cw.toFloat() / ch).roundToInt().coerceIn(16, REC_MAX_WIDTH)
        val cut = Bitmap.createBitmap(bitmap, l, t, cw, ch)
        val scaled = Bitmap.createScaledBitmap(cut, width, REC_HEIGHT, true)
        if (cut != bitmap) cut.recycle()
        return scaled
    }

    private class Decoded(val text: String, val confidence: Float, val positions: List<Int>, val steps: Int)

    /** Liest einen Ausschnitt der Höhe [REC_HEIGHT] (Greedy-CTC: je Zeitschritt das wahrscheinlichste Zeichen). */
    private fun decode(strip: Bitmap): Decoded? {
        val width = strip.width
        val pixels = IntArray(width * REC_HEIGHT)
        strip.getPixels(pixels, 0, width, 0, 0, width, REC_HEIGHT)
        val plane = width * REC_HEIGHT
        val input = FloatBuffer.allocate(3 * plane)
        for (i in 0 until plane) {
            val p = pixels[i]
            input.put(i, (p and 0xFF) / 127.5f - 1f)
            input.put(plane + i, (p shr 8 and 0xFF) / 127.5f - 1f)
            input.put(2 * plane + i, (p shr 16 and 0xFF) / 127.5f - 1f)
        }
        val (steps, classes, logits) =
            OnnxTensor.createTensor(env, input, longArrayOf(1, 3, REC_HEIGHT.toLong(), width.toLong())).use { tensor ->
                rec.run(mapOf(rec.inputNames.first() to tensor)).use { out ->
                    val tensorOut = out[0] as OnnxTensor
                    val shape = tensorOut.info.shape
                    val fb = tensorOut.floatBuffer
                    Triple(shape[1].toInt(), shape[2].toInt(), FloatArray(fb.remaining()).also { fb.get(it) })
                }
            }
        check(classes == chars.size) { "Wörterbuch passt nicht zum Modell ($classes ≠ ${chars.size})" }

        val text = StringBuilder()
        val positions = mutableListOf<Int>()
        var probSum = 0f
        var prev = 0
        for (s in 0 until steps) {
            var best = 0
            var bestP = logits[s * classes]
            for (c in 1 until classes) {
                val v = logits[s * classes + c]
                if (v > bestP) { best = c; bestP = v }
            }
            if (best != 0 && best != prev) {
                text.append(chars[best])
                positions.add(s)
                probSum += bestP
            }
            prev = best
        }
        if (text.isBlank()) return null
        return Decoded(text.toString(), probSum / positions.size, positions, steps)
    }

    private fun read(bitmap: Bitmap, tb: TextBox): Line? {
        val box = tb.box
        val strip = crop(bitmap, tb) ?: return null
        var decoded = decode(strip)
        var rotated = tb.corners != null
        // Auf dem Kopf stehender Text (eingeklebte Seite, Stempel) wird unsicher gelesen:
        // dieselbe Zeile um 180° gedreht noch einmal versuchen.
        if ((decoded?.confidence ?: 0f) < FLIP_BELOW && strip.width >= REC_HEIGHT * 1.5f) {
            val flipped = Bitmap.createBitmap(
                strip, 0, 0, strip.width, strip.height, Matrix().apply { postRotate(180f) }, true,
            )
            val other = decode(flipped)
            flipped.recycle()
            if (other != null && other.confidence > (decoded?.confidence ?: 0f) + FLIP_GAIN) {
                decoded = other
                rotated = true
            }
        }
        strip.recycle()
        val d = decoded ?: return null
        if (d.confidence < MIN_CONFIDENCE) return null
        if (rotated) return Line(d.text.trim(), box, d.confidence, emptyList(), rotated = true)

        // Wörter mit Position aus den CTC-Zeitschritten – Dart trennt daran die
        // Spalten des Hefts („Körpergewicht“ | „Körperlänge“ | „Kopfumfang“).
        val stepWidth = (box.right - box.left) / d.steps
        val words = mutableListOf<Pair<String, Box>>()
        var word = StringBuilder()
        var first = 0
        var last = 0
        fun flush() {
            if (word.isEmpty()) return
            words.add(word.toString() to Box(box.left + first * stepWidth, box.top, box.left + (last + 1) * stepWidth, box.bottom))
            word = StringBuilder()
        }
        for ((i, c) in d.text.withIndex()) {
            if (c == ' ') {
                flush()
                continue
            }
            if (word.isEmpty()) first = d.positions[i]
            word.append(c)
            last = d.positions[i]
        }
        flush()
        return Line(d.text.trim(), box, d.confidence, words)
    }

    private fun session(asset: String): OrtSession {
        val bytes = context.assets.open(asset).use { it.readBytes() }
        val options = OrtSession.SessionOptions().apply {
            setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
            setIntraOpNumThreads(max(1, min(4, Runtime.getRuntime().availableProcessors())))
            // KleidiAI-Kernel lösen auf manchen ARM-Systemen (u. a. Emulator auf Apple Silicon)
            // SIGILL aus, weil CPU-Merkmale falsch gemeldet werden.
            addConfigEntry("mlas.disable_kleidiai", "1")
        }
        return env.createSession(bytes, options)
    }

    override fun close() {
        detSession?.close()
        recSession?.close()
        detSession = null
        recSession = null
    }

    companion object {
        /** Lange Seite für die Detektion – kleiner Drucktext im Heft braucht mehr als die üblichen 960 px. */
        private const val DET_SIDE = 1600
        private const val THRESH = 0.3f
        private const val BOX_THRESH = 0.6f
        private const val UNCLIP = 1.5f
        private const val MIN_SIZE = 3
        private const val SPLIT_FACTOR = 2.2f
        private const val REC_HEIGHT = 48
        private const val REC_MAX_WIDTH = 3200
        private const val MIN_CONFIDENCE = 0.5f

        /** Neigung wird erst bei Flächen mit so vielen Pixeln und deutlichem Gewinn gegenüber „gerade“ übernommen. */
        private const val MIN_SKEW_PIXELS = 120
        private const val SKEW_GAIN = 1.2f
        private const val MIN_TILT_FILL = 0.35f
        private const val TILT_FILL_GAIN = 1.3f

        /** Unsicher gelesene Zeilen werden zusätzlich um 180° gedreht gelesen. */
        private const val FLIP_BELOW = 0.8f
        private const val FLIP_GAIN = 0.1f

        /** Zeilen aus verschiedenen Durchgängen gelten als dieselbe Zeile, wenn Schnitt/Vereinigung so groß ist. */
        private const val MERGE_OVERLAP = 0.35f
    }
}
