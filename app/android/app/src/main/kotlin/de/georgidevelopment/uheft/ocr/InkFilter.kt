package de.georgidevelopment.uheft.ocr

import android.graphics.Bitmap
import kotlin.math.max
import kotlin.math.min

/**
 * Blendet Stempelfarbe aus: Praxisstempel liegen oft über gedrucktem und handgeschriebenem Text.
 * Stempelfarbe ist hier Rot, Magenta und Violett; Blau bleibt, weil Kugelschreiber genauso blau ist.
 */
object InkFilter {
    /** Mindestanteil an Stempelpixeln, ab dem sich ein zweiter Durchgang lohnt. */
    private const val MIN_SHARE = 0.003f

    /** Zwei Fassungen eines Fotos: [without] ohne Stempelfarbe, [only] nur mit Stempelfarbe (Rest Papierfarbe). */
    class Split(val without: Bitmap, val only: Bitmap)

    /**
     * Trennt Stempelfarbe vom Rest (Papierfarbe füllt die Lücken) – oder `null`, wenn kaum
     * etwas davon vorkommt.
     */
    fun split(bitmap: Bitmap): Split? {
        val w = bitmap.width
        val h = bitmap.height
        val px = IntArray(w * h)
        bitmap.getPixels(px, 0, w, 0, 0, w, h)
        val ink = inkMask(px, w, h) ?: return null
        val paper = paperColor(px)

        val only = IntArray(px.size) { if (ink[it]) px[it] else paper }
        val onlyBitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        onlyBitmap.setPixels(only, 0, w, 0, 0, w, h)
        for (i in px.indices) if (ink[i]) px[i] = paper
        val withoutBitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        withoutBitmap.setPixels(px, 0, w, 0, 0, w, h)
        return Split(withoutBitmap, onlyBitmap)
    }

    /** Stempelpixel samt Rändern (je zwei Pixel verbreitert) – `null`, wenn es kaum welche gibt. */
    private fun inkMask(px: IntArray, w: Int, h: Int): BooleanArray? {
        val mask = BooleanArray(px.size)
        var hits = 0
        for (i in px.indices) {
            if (isStampInk(px[i])) {
                mask[i] = true
                hits++
            }
        }
        if (hits < px.size * MIN_SHARE) return null
        // Ränder der Striche sind blasser: waagerecht, dann senkrecht verbreitern.
        return grow(grow(mask, w, h, horizontal = true), w, h, horizontal = false)
    }

    private fun grow(mask: BooleanArray, w: Int, h: Int, horizontal: Boolean): BooleanArray {
        val out = BooleanArray(mask.size)
        for (y in 0 until h) {
            for (x in 0 until w) {
                if (!mask[y * w + x]) continue
                for (d in -2..2) {
                    val nx = if (horizontal) x + d else x
                    val ny = if (horizontal) y else y + d
                    if (nx in 0 until w && ny in 0 until h) out[ny * w + nx] = true
                }
            }
        }
        return out
    }

    /** Rot, Magenta, Violett: kräftige Farbe (nicht Papier, nicht Grau) mit Farbton 255°–360° bzw. 0°–15°. */
    private fun isStampInk(p: Int): Boolean {
        val r = p shr 16 and 0xFF
        val g = p shr 8 and 0xFF
        val b = p and 0xFF
        val hi = max(r, max(g, b))
        val lo = min(r, min(g, b))
        if (hi < 70 || hi == 0) return false
        val sat = (hi - lo).toFloat() / hi
        if (sat < 0.28f) return false
        val d = (hi - lo).toFloat()
        val hue = when (hi) {
            r -> 60f * (((g - b) / d) % 6f)
            g -> 60f * ((b - r) / d + 2f)
            else -> 60f * ((r - g) / d + 4f)
        }.let { if (it < 0) it + 360f else it }
        return hue >= 255f || hue <= 15f
    }

    /** Papierfarbe: Mittelwert der hellsten Pixel eines groben Rasters. */
    private fun paperColor(px: IntArray): Int {
        val sample = ArrayList<Int>(px.size / 16 + 1)
        var i = 0
        while (i < px.size) {
            sample.add(px[i])
            i += 16
        }
        sample.sortBy { (it shr 16 and 0xFF) + (it shr 8 and 0xFF) + (it and 0xFF) }
        val top = sample.subList(sample.size * 6 / 10, sample.size)
        var r = 0L
        var g = 0L
        var b = 0L
        for (c in top) {
            r += c shr 16 and 0xFF
            g += c shr 8 and 0xFF
            b += c and 0xFF
        }
        val n = max(1, top.size)
        return 0xFF shl 24 or ((r / n).toInt() shl 16) or ((g / n).toInt() shl 8) or (b / n).toInt()
    }
}
