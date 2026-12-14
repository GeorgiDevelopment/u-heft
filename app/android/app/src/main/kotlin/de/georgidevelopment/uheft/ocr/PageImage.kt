package de.georgidevelopment.uheft.ocr

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import androidx.exifinterface.media.ExifInterface
import java.io.File
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/** Aufbereitung von Heftfotos ohne OpenCV: aufrecht laden, Seite finden, entzerren. */
object PageImage {
    /** Lädt das Bild höchstens [maxSide] Pixel groß und dreht es gemäß EXIF aufrecht. */
    fun loadUpright(path: String, maxSide: Int): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        require(bounds.outWidth > 0) { "Bild nicht lesbar" }
        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxSide) sample *= 2
        var bitmap = BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = sample })
            ?: throw IllegalArgumentException("Bild nicht lesbar")
        val matrix = Matrix()
        val longSide = max(bitmap.width, bitmap.height)
        if (longSide > maxSide) matrix.postScale(maxSide.toFloat() / longSide, maxSide.toFloat() / longSide)
        when (ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { matrix.postRotate(90f); matrix.postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_TRANSVERSE -> { matrix.postRotate(270f); matrix.postScale(-1f, 1f) }
        }
        if (!matrix.isIdentity) {
            val transformed = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
            if (transformed != bitmap) bitmap.recycle()
            bitmap = transformed
        }
        return bitmap
    }

    fun saveJpeg(bitmap: Bitmap, file: File) {
        file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 92, it) }
    }

    /**
     * Sucht die vier Ecken der Heftseite (oben links, oben rechts, unten rechts,
     * unten links) als x/y-Paare in Bildpixeln. Die Seite hebt sich farblich vom
     * Untergrund ab, dessen Farbe am Bildrand gemessen wird. Liefert `null`, wenn
     * keine Seite eindeutig zu finden ist (z. B. formatfüllend fotografiert).
     */
    fun detectCorners(bitmap: Bitmap): FloatArray? {
        val scale = 400f / max(bitmap.width, bitmap.height)
        val w = max(1, (bitmap.width * scale).roundToInt())
        val h = max(1, (bitmap.height * scale).roundToInt())
        val small = Bitmap.createScaledBitmap(bitmap, w, h, true)
        val px = IntArray(w * h)
        small.getPixels(px, 0, w, 0, 0, w, h)
        if (small != bitmap) small.recycle()

        // Untergrundfarbe: Median der Randpixel je Kanal.
        val border = buildList {
            for (x in 0 until w) { add(px[x]); add(px[(h - 1) * w + x]) }
            for (y in 0 until h) { add(px[y * w]); add(px[y * w + w - 1]) }
        }
        fun median(shift: Int) = border.map { it shr shift and 0xFF }.sorted()[border.size / 2]
        val bgR = median(16)
        val bgG = median(8)
        val bgB = median(0)
        val dist = IntArray(px.size) { i ->
            val p = px[i]
            val dr = Color.red(p) - bgR
            val dg = Color.green(p) - bgG
            val db = Color.blue(p) - bgB
            min(255, sqrt((dr * dr + dg * dg + db * db).toFloat()).toInt())
        }
        val threshold = otsu(dist)
        val mask = BooleanArray(px.size) { dist[it] > threshold }

        // Größte zusammenhängende Fläche = Seite.
        val label = IntArray(px.size)
        val queue = IntArray(px.size)
        var bestLabel = 0
        var bestSize = 0
        var current = 0
        for (start in px.indices) {
            if (!mask[start] || label[start] != 0) continue
            current++
            var head = 0
            var tail = 0
            queue[tail++] = start
            label[start] = current
            while (head < tail) {
                val i = queue[head++]
                val x = i % w
                for (n in intArrayOf(if (x > 0) i - 1 else -1, if (x < w - 1) i + 1 else -1, i - w, i + w)) {
                    if (n in px.indices && mask[n] && label[n] == 0) {
                        label[n] = current
                        queue[tail++] = n
                    }
                }
            }
            if (tail > bestSize) { bestSize = tail; bestLabel = current }
        }
        val area = bestSize.toFloat() / px.size
        if (area < 0.2f || area > 0.97f) return null

        // Ecken = Extrempunkte entlang der Diagonalen.
        var tl = 0; var tr = 0; var br = 0; var bl = 0
        var tlV = Int.MAX_VALUE; var trV = Int.MIN_VALUE; var brV = Int.MIN_VALUE; var blV = Int.MAX_VALUE
        for (i in px.indices) {
            if (label[i] != bestLabel) continue
            val x = i % w
            val y = i / w
            if (x + y < tlV) { tlV = x + y; tl = i }
            if (x + y > brV) { brV = x + y; br = i }
            if (x - y > trV) { trV = x - y; tr = i }
            if (x - y < blV) { blV = x - y; bl = i }
        }
        val corners = floatArrayOf(
            *point(tl, w, scale), *point(tr, w, scale), *point(br, w, scale), *point(bl, w, scale),
        )
        // Eine Seite ist eine geschlossene Fläche: Sie muss ihr Viereck weitgehend füllen.
        // Sonst wurde nur Schrift oder ein grauer Kasten gefunden.
        val quad = quadArea(corners) * scale * scale
        return if (quad > 0 && bestSize / quad >= 0.8f) corners else null
    }

    private fun quadArea(c: FloatArray): Float {
        var sum = 0f
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            sum += c[2 * i] * c[2 * j + 1] - c[2 * j] * c[2 * i + 1]
        }
        return kotlin.math.abs(sum) / 2
    }

    private fun point(i: Int, w: Int, scale: Float) = floatArrayOf((i % w + 0.5f) / scale, (i / w + 0.5f) / scale)

    private fun otsu(values: IntArray): Int {
        val hist = IntArray(256)
        for (v in values) hist[v]++
        val total = values.size.toDouble()
        val sumAll = (0 until 256).sumOf { it.toDouble() * hist[it] }
        var weightB = 0.0
        var sumB = 0.0
        var best = 0.0
        var threshold = 128
        for (t in 0 until 256) {
            weightB += hist[t]
            if (weightB == 0.0 || weightB == total) continue
            sumB += t.toDouble() * hist[t]
            val meanB = sumB / weightB
            val meanF = (sumAll - sumB) / (total - weightB)
            val between = weightB * (total - weightB) * (meanB - meanF) * (meanB - meanF)
            if (between > best) { best = between; threshold = t }
        }
        return threshold
    }

    /**
     * Entzerrt das Viereck [corners] (oben links, oben rechts, unten rechts,
     * unten links) zu einem Rechteck – wie ein Dokumentenscanner.
     */
    fun warp(bitmap: Bitmap, corners: FloatArray, maxSide: Int): Bitmap {
        require(corners.size == 8)
        fun len(a: Int, b: Int) = hypot(corners[2 * a] - corners[2 * b], corners[2 * a + 1] - corners[2 * b + 1])
        var outW = max(len(0, 1), len(3, 2))
        var outH = max(len(0, 3), len(1, 2))
        val s = min(1f, maxSide / max(outW, outH))
        outW *= s
        outH *= s
        val width = max(1, outW.roundToInt())
        val height = max(1, outH.roundToInt())
        val matrix = Matrix()
        val dst = floatArrayOf(0f, 0f, width.toFloat(), 0f, width.toFloat(), height.toFloat(), 0f, height.toFloat())
        check(matrix.setPolyToPoly(corners, 0, dst, 0, 4)) { "Ecken ergeben kein Viereck" }
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        Canvas(out).apply {
            drawColor(Color.WHITE)
            drawBitmap(bitmap, matrix, Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG))
        }
        return out
    }
}
