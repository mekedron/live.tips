import Flutter
import UIKit
import app_links

class SceneDelegate: FlutterSceneDelegate {
  // A link that starts the app comes only here. app_links hears of those that
  // come later.
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    if let link = connectionOptions.userActivities.lazy.compactMap({ $0.webpageURL }).first {
      AppLinks.shared.handleLink(url: link)
    }
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }
}
