import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Erinnerungen auch anzeigen, während die App offen ist (flutter_local_notifications).
    UNUserNotificationCenter.current().delegate = self
    excludeAppDataFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Datenbank und Scans nicht ins iCloud-/Computer-Backup: Die Schlüssel liegen im
  /// Schlüsselbund nur auf diesem Gerät, übertragene Daten wären ohne sie unlesbar.
  /// Umziehen geht über die eigene, verschlüsselte U-Heft-Sicherung.
  private func excludeAppDataFromBackup() {
    guard var url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    else { return }
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? url.setResourceValues(values)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OcrPlugin") {
      OcrPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BackupFolderPlugin") {
      BackupFolderPlugin.register(with: registrar)
    }
    // Fenster-Schutz: unter iOS nur die native Abdeckung im App-Umschalter (siehe SceneDelegate). Bildschirmfotos
    // lassen sich unter iOS nicht sperren – `setBlockCapture` ist hier wirkungslos.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WindowPlugin") {
      FlutterMethodChannel(name: "de.georgidevelopment.uheft/window", binaryMessenger: registrar.messenger())
        .setMethodCallHandler { call, result in
          switch call.method {
          case "setHideInRecents":
            SceneDelegate.coverInAppSwitcher = (call.arguments as? [String: Any])?["hide"] as? Bool == true
            result(nil)
          case "setBlockCapture":
            result(nil)
          default:
            result(FlutterMethodNotImplemented)
          }
        }
    }
  }
}
