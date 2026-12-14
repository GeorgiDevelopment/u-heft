import Flutter
import UIKit
import UniformTypeIdentifiers

/// Ordner für automatische Sicherungen (Dateien-App: iCloud Drive, „Auf meinem
/// iPhone“, andere Anbieter). Die App merkt sich den Ordner als Bookmark und
/// schreibt koordiniert hinein – das Hochladen übernimmt der Anbieter.
final class BackupFolderPlugin: NSObject, FlutterPlugin, UIDocumentPickerDelegate {
  private static let bookmarkKey = "backupFolderBookmark"
  private let queue = DispatchQueue(label: "de.georgidevelopment.uheft.backup", qos: .utility)
  private var pending: FlutterResult?
  private var pickingFolder = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "de.georgidevelopment.uheft/backup_folder", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(BackupFolderPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "current":
      run(result) { try self.folderURL().map { ["name": $0.lastPathComponent] } as Any? }
    case "pick":
      present(result, folder: true)
    case "pickFile":
      present(result, folder: false)
    case "write":
      guard let name = args["name"] as? String, let path = args["path"] as? String else {
        return result(FlutterError(code: "bad_args", message: "name/path fehlt", details: nil))
      }
      run(result) {
        try self.withFolder { folder in
          try self.coordinatedReplace(at: folder.appendingPathComponent(name), with: URL(fileURLWithPath: path))
        }
        return nil
      }
    case "list":
      run(result) {
        try self.withFolder { folder -> Any? in
          let urls = try FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles])
          return urls.compactMap { url -> [String: Any]? in
            // Noch nicht geladene iCloud-Dateien heißen „.name.icloud“ – werden oben übersprungen.
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            return ["name": url.lastPathComponent, "size": size]
          }
        }
      }
    case "delete":
      guard let name = args["name"] as? String else {
        return result(FlutterError(code: "bad_args", message: "name fehlt", details: nil))
      }
      run(result) {
        try self.withFolder { folder in
          var error: NSError?
          var thrown: Error?
          NSFileCoordinator().coordinate(
            writingItemAt: folder.appendingPathComponent(name), options: .forDeleting, error: &error
          ) { url in
            do { try FileManager.default.removeItem(at: url) } catch { thrown = error }
          }
          if let e = error ?? thrown { throw e }
        }
        return nil
      }
    case "clear":
      UserDefaults.standard.removeObject(forKey: Self.bookmarkKey)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Auswahl

  private func present(_ result: @escaping FlutterResult, folder: Bool) {
    guard pending == nil else {
      return result(FlutterError(code: "busy", message: "Auswahl läuft bereits", details: nil))
    }
    let picker = folder
      ? UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
      : UIDocumentPickerViewController(forOpeningContentTypes: [.data, .item], asCopy: true)
    picker.delegate = self
    picker.allowsMultipleSelection = false
    guard let top = Self.topViewController() else {
      return result(FlutterError(code: "unavailable", message: "Kein Fenster", details: nil))
    }
    pending = result
    pickingFolder = folder
    top.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let result = pending, let url = urls.first else { return documentPickerWasCancelled(controller) }
    pending = nil
    if pickingFolder {
      run(result) {
        guard url.startAccessingSecurityScopedResource() else {
          throw Failure.unavailable("Kein Zugriff auf den Ordner")
        }
        defer { url.stopAccessingSecurityScopedResource() }
        let bookmark = try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
        UserDefaults.standard.set(bookmark, forKey: Self.bookmarkKey)
        return ["name": url.lastPathComponent]
      }
    } else {
      run(result) {
        // Kopie (asCopy) in den eigenen Temp-Ordner verschieben.
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("import", isDirectory: true)
        try? FileManager.default.removeItem(at: dir)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let target = dir.appendingPathComponent(url.lastPathComponent)
        try FileManager.default.moveItem(at: url, to: target)
        return target.path
      }
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pending?(nil)
    pending = nil
  }

  // MARK: Zugriff

  private enum Failure: Error {
    case unavailable(String)
  }

  /// Aufgelöstes Bookmark (erneuert, wenn veraltet); `nil` = kein Ordner gewählt.
  private func folderURL() throws -> URL? {
    guard let data = UserDefaults.standard.data(forKey: Self.bookmarkKey) else { return nil }
    var stale = false
    guard let url = try? URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
    else { throw Failure.unavailable("Ordner nicht mehr vorhanden") }
    if stale, url.startAccessingSecurityScopedResource() {
      defer { url.stopAccessingSecurityScopedResource() }
      if let fresh = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil) {
        UserDefaults.standard.set(fresh, forKey: Self.bookmarkKey)
      }
    }
    return url
  }

  private func withFolder<T>(_ body: (URL) throws -> T) throws -> T {
    guard let url = try folderURL() else { throw Failure.unavailable("Kein Ordner gewählt") }
    guard url.startAccessingSecurityScopedResource() else { throw Failure.unavailable("Kein Zugriff auf den Ordner") }
    defer { url.stopAccessingSecurityScopedResource() }
    return try body(url)
  }

  /// Ersetzt die Zieldatei koordiniert (wichtig für iCloud Drive).
  private func coordinatedReplace(at target: URL, with source: URL) throws {
    var error: NSError?
    var thrown: Error?
    NSFileCoordinator().coordinate(writingItemAt: target, options: .forReplacing, error: &error) { url in
      do {
        let fm = FileManager.default
        if fm.fileExists(atPath: url.path) { try fm.removeItem(at: url) }
        try fm.copyItem(at: source, to: url)
      } catch {
        thrown = error
      }
    }
    if let e = error ?? thrown { throw e }
  }

  /// Arbeit im Hintergrund, Antwort auf dem Main-Thread; Fehler als Codes für Dart.
  private func run(_ result: @escaping FlutterResult, _ task: @escaping () throws -> Any?) {
    queue.async {
      do {
        let value = try task()
        DispatchQueue.main.async { result(value) }
      } catch Failure.unavailable(let message) {
        DispatchQueue.main.async { result(FlutterError(code: "unavailable", message: message, details: nil)) }
      } catch let error as CocoaError where error.code == .fileWriteNoPermission || error.code == .fileReadNoPermission {
        DispatchQueue.main.async {
          result(FlutterError(code: "unavailable", message: error.localizedDescription, details: nil))
        }
      } catch {
        DispatchQueue.main.async { result(FlutterError(code: "io", message: error.localizedDescription, details: nil)) }
      }
    }
  }

  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}
