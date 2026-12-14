package de.georgidevelopment.uheft

import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import de.georgidevelopment.uheft.backup.BackupFolderHandler
import de.georgidevelopment.uheft.ocr.PaddleOcr
import de.georgidevelopment.uheft.ocr.PageImage
import de.georgidevelopment.uheft.ocr.QrDecoder
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors

// FragmentActivity wird von local_auth (Biometrie) benötigt.
class MainActivity : FlutterFragmentActivity() {
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val ocr by lazy { PaddleOcr(applicationContext) }

    // Als Feld: registriert Ergebnis-Callbacks, das geht nur vor onStart.
    private val backupFolder = BackupFolderHandler(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Reste der früheren Tesseract-Version entfernen.
        executor.execute { File(noBackupFilesDir, "tesseract").deleteRecursively() }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.georgidevelopment.uheft/backup_folder")
            .setMethodCallHandler(backupFolder)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.georgidevelopment.uheft/window")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setHideInRecents" -> hideInRecents = call.argument<Boolean>("hide") == true
                    "setBlockCapture" -> {
                        val reason = call.argument<String>("reason") ?: "default"
                        if (call.argument<Boolean>("block") == true) captureBlockers.add(reason)
                        else captureBlockers.remove(reason)
                    }
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                applyWindowProtection()
                result.success(null)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.georgidevelopment.uheft/ocr")
            .setMethodCallHandler { call, result ->
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("bad_args", "path fehlt", null)
                    return@setMethodCallHandler
                }
                val task: (() -> Any)? = when (call.method) {
                    "recognize" -> { -> recognize(path) }
                    "prepare" -> { -> prepare(path) }
                    "warp" -> { -> warp(path, call) }
                    "decodeQr" -> { -> QrDecoder.decode(path) ?: "" }
                    else -> null
                }
                if (task == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                executor.execute {
                    try {
                        val value = task()
                        mainHandler.post { result.success(value) }
                    } catch (e: Exception) {
                        mainHandler.post { result.error("${call.method}_failed", e.message, null) }
                    }
                }
            }
    }

    override fun onDestroy() {
        executor.execute { ocr.close() }
        executor.shutdown()
        backupFolder.close()
        super.onDestroy()
    }

    /** App-Sperre eingeschaltet: Inhalt nicht als Vorschau im App-Umschalter. */
    private var hideInRecents = false

    /** Gründe, Bildschirmfotos zu sperren (App gesperrt, Kopplungs-QR-Code sichtbar). */
    private val captureBlockers = mutableSetOf<String>()

    /**
     * Bildschirmfotos sind erlaubt, solange die App entsperrt ist. Den App-Umschalter verdeckt ab Android 13
     * `setRecentsScreenshotEnabled`; davor gibt es dafür nur FLAG_SECURE, das auch Bildschirmfotos sperrt – bei
     * eingeschalteter App-Sperre bleiben sie unter Android 12 und älter deshalb gesperrt.
     */
    private fun applyWindowProtection() {
        val hasRecentsSwitch = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
        val secure = captureBlockers.isNotEmpty() || (hideInRecents && !hasRecentsSwitch)
        if (secure) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        if (hasRecentsSwitch) setRecentsScreenshotEnabled(!hideInRecents)
    }

    /**
     * Texterkennung (PaddleOCR, vollständig auf dem Gerät). Liefert Zeilen und
     * Wörter mit Position in Pixeln des aufrecht gedrehten Bilds.
     */
    private fun recognize(path: String): Map<String, Any> {
        val bitmap = PageImage.loadUpright(path, MAX_SIDE)
        try {
            val lines = ocr.recognize(bitmap)
            fun box(text: String, b: PaddleOcr.Box) = mapOf(
                "text" to text,
                "left" to b.left.toDouble(),
                "top" to b.top.toDouble(),
                "right" to b.right.toDouble(),
                "bottom" to b.bottom.toDouble(),
            )
            return mapOf(
                "lines" to lines.map { box(it.text, it.box) + ("rotated" to it.rotated) },
                "words" to lines.flatMap { line -> line.words.map { (text, b) -> box(text, b) } },
            )
        } finally {
            bitmap.recycle()
        }
    }

    /**
     * Bringt ein Foto in Normalform (aufrecht, verkleinert, ohne EXIF) und schlägt
     * die Ecken der Heftseite für den Zuschnitt vor.
     */
    private fun prepare(path: String): Map<String, Any?> {
        val bitmap = PageImage.loadUpright(path, MAX_SIDE)
        try {
            val out = scanFile()
            PageImage.saveJpeg(bitmap, out)
            return mapOf(
                "path" to out.absolutePath,
                "width" to bitmap.width,
                "height" to bitmap.height,
                "corners" to PageImage.detectCorners(bitmap)?.map { it.toDouble() },
            )
        } finally {
            bitmap.recycle()
        }
    }

    /** Schneidet die Seite entlang der vier Ecken aus und entzerrt sie. */
    private fun warp(path: String, call: MethodCall): String {
        val corners = call.argument<List<Double>>("corners")?.map { it.toFloat() }?.toFloatArray()
            ?: throw IllegalArgumentException("corners fehlt")
        val bitmap = PageImage.loadUpright(path, MAX_SIDE)
        try {
            val warped = PageImage.warp(bitmap, corners, MAX_SIDE)
            val out = scanFile()
            PageImage.saveJpeg(warped, out)
            warped.recycle()
            return out.absolutePath
        } finally {
            bitmap.recycle()
        }
    }

    /** Zwischenstände im Cache – Dart löscht sie nach dem verschlüsselten Speichern. */
    private fun scanFile() = File(cacheDir, "scan").apply { mkdirs() }.let { File(it, "${UUID.randomUUID()}.jpg") }

    companion object {
        private const val MAX_SIDE = 2000
    }
}
