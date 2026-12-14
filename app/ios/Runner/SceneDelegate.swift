import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// Bei eingeschalteter App-Sperre gesetzt (Kanal `de.georgidevelopment.uheft/window`, `setHideInRecents`).
  static var coverInAppSwitcher = false

  private var cover: UIView?

  // iOS nimmt den Schnappschuss für den App-Umschalter kurz nach `sceneWillResignActive`. Die Abdeckung in Flutter
  // erscheint erst mit dem nächsten Frame und kann zu spät kommen. Deshalb legt sich hier zusätzlich und sofort der
  // Startbildschirm über das Fenster (Sicherheitsaudit B7).
  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    guard Self.coverInAppSwitcher, cover == nil, let window else { return }
    let view =
      UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view ?? UIView()
    view.backgroundColor = view.backgroundColor ?? .systemBackground
    view.frame = window.bounds
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(view)
    cover = view
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    cover?.removeFromSuperview()
    cover = nil
  }
}
