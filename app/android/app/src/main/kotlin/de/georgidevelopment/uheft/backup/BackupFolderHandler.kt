package de.georgidevelopment.uheft.backup

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import androidx.activity.result.contract.ActivityResultContracts
import androidx.documentfile.provider.DocumentFile
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.IOException
import java.util.concurrent.Executors

/**
 * Ordner für automatische Sicherungen über das Speicherzugriffs-Framework
 * (lokaler Speicher, Nextcloud, Google Drive … – je nach installierten Apps).
 * Die App braucht dafür keine Netzwerkberechtigung; das Hochladen übernimmt
 * der jeweilige Speicheranbieter.
 *
 * Muss als Feld der Activity erzeugt werden: `registerForActivityResult` ist
 * nur vor `onStart` erlaubt.
 */
class BackupFolderHandler(private val activity: FragmentActivity) : MethodChannel.MethodCallHandler {
    // Mehrere Threads: Hängt ein Speicheranbieter (z. B. Cloud-App ohne Netz), blockiert er nicht alle späteren
    // Aufrufe. Dart serialisiert Sichern und Wiederherstellen ohnehin (BackupLock) und bricht nach einem Zeitlimit ab.
    private val executor = Executors.newCachedThreadPool()
    private val main = Handler(Looper.getMainLooper())
    private val prefs by lazy { activity.getSharedPreferences("backup_folder", Context.MODE_PRIVATE) }
    private var pendingFolder: MethodChannel.Result? = null
    private var pendingFile: MethodChannel.Result? = null

    private val pickTree = activity.registerForActivityResult(ActivityResultContracts.OpenDocumentTree()) { uri ->
        val result = pendingFolder ?: return@registerForActivityResult
        pendingFolder = null
        if (uri == null) return@registerForActivityResult result.success(null)
        run(result) {
            val resolver = activity.contentResolver
            val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
            resolver.takePersistableUriPermission(uri, flags)
            treeUri()?.takeIf { it != uri }?.let { old -> releasePermission(old) }
            prefs.edit().putString(KEY_TREE, uri.toString()).apply()
            info(uri)
        }
    }

    private val pickDocument = activity.registerForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        val result = pendingFile ?: return@registerForActivityResult
        pendingFile = null
        if (uri == null) return@registerForActivityResult result.success(null)
        run(result) { copyToCache(uri) }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "current" -> run(result) { treeUri()?.let { info(it) } }
            "pick" -> {
                if (pendingFolder != null) return result.error("busy", "Auswahl läuft bereits", null)
                pendingFolder = result
                pickTree.launch(treeUri())
            }
            "pickFile" -> {
                if (pendingFile != null) return result.error("busy", "Auswahl läuft bereits", null)
                pendingFile = result
                pickDocument.launch(arrayOf("*/*"))
            }
            "write" -> {
                val name = call.argument<String>("name")
                val path = call.argument<String>("path")
                if (name == null || path == null) return result.error("bad_args", "name/path fehlt", null)
                run(result) { write(name, File(path)); null }
            }
            "list" -> run(result) {
                folder().listFiles().filter { it.isFile }.map { mapOf("name" to (it.name ?: ""), "size" to it.length()) }
            }
            "delete" -> {
                val name = call.argument<String>("name") ?: return result.error("bad_args", "name fehlt", null)
                run(result) { folder().findFile(name)?.delete(); null }
            }
            "clear" -> run(result) {
                treeUri()?.let { releasePermission(it) }
                prefs.edit().remove(KEY_TREE).apply()
                null
            }
            else -> result.notImplemented()
        }
    }

    fun close() = executor.shutdown()

    private fun treeUri(): Uri? = prefs.getString(KEY_TREE, null)?.let(Uri::parse)

    private fun info(uri: Uri): Map<String, Any> =
        mapOf("name" to (DocumentFile.fromTreeUri(activity, uri)?.name ?: "Ordner"))

    /** Gewählter Ordner, wenn die Berechtigung noch besteht. */
    private fun folder(): DocumentFile {
        val uri = treeUri() ?: throw Unavailable("kein Ordner gewählt")
        val granted = activity.contentResolver.persistedUriPermissions.any { it.uri == uri && it.isWritePermission }
        val dir = DocumentFile.fromTreeUri(activity, uri)
        if (!granted || dir == null || !dir.exists() || !dir.canWrite()) throw Unavailable("keine Berechtigung")
        return dir
    }

    /**
     * Direkt unter dem Endnamen schreiben, bei einem Fehler wieder löschen. Kein Zwischenname mit
     * anschließendem Umbenennen: Cloud-Anbieter wie Nextcloud laden erst nach dem Schließen im Hintergrund
     * hoch – ein sofortiges Umbenennen lässt diesen Upload ins Leere laufen (auf dem Server bleibt eine leere
     * Datei). Außerdem lehnt Nextcloud `.part` als Dateityp ab. Eine abgebrochene Sicherung erkennt die
     * Wiederherstellung an der Prüfsumme; der Zeitstempel im Namen verhindert, dass sie eine ältere ersetzt.
     */
    private fun write(name: String, source: File) {
        val dir = folder()
        dir.findFile(name)?.delete()
        val target = dir.createFile(MIME, name) ?: throw IOException("Datei konnte nicht angelegt werden")
        try {
            copy(source, target.uri)
        } catch (e: Exception) {
            target.delete()
            throw e
        }
    }

    private fun copy(source: File, target: Uri) {
        val out = activity.contentResolver.openOutputStream(target, "wt") ?: throw IOException("Ziel nicht beschreibbar")
        out.use { o -> FileInputStream(source).use { it.copyTo(o) } }
    }

    private fun copyToCache(uri: Uri): String {
        val name = activity.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }?.replace(Regex("[^A-Za-z0-9._-]"), "_") ?: "import.uheft"
        val dir = File(activity.cacheDir, "import").apply { deleteRecursively(); mkdirs() }
        val target = File(dir, name)
        val input = activity.contentResolver.openInputStream(uri) ?: throw IOException("Datei nicht lesbar")
        input.use { i -> target.outputStream().use { i.copyTo(it) } }
        return target.absolutePath
    }

    private fun releasePermission(uri: Uri) {
        val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        try {
            activity.contentResolver.releasePersistableUriPermission(uri, flags)
        } catch (_: SecurityException) {
            // war schon entzogen
        }
    }

    /** Arbeit im Hintergrund, Antwort auf dem Main-Thread; Fehler als Codes für Dart. */
    private fun run(result: MethodChannel.Result, task: () -> Any?) {
        executor.execute {
            try {
                val value = task()
                main.post { result.success(value) }
            } catch (e: Unavailable) {
                main.post { result.error("unavailable", e.message, null) }
            } catch (e: SecurityException) {
                main.post { result.error("unavailable", e.message, null) }
            } catch (e: Throwable) {
                // Auch Errors (z. B. OutOfMemoryError) beantworten – sonst wartet Dart für immer.
                main.post { result.error("io", e.message ?: e.javaClass.simpleName, null) }
            }
        }
    }

    private class Unavailable(message: String) : Exception(message)

    companion object {
        private const val KEY_TREE = "tree"
        private const val MIME = "application/octet-stream"
    }
}
