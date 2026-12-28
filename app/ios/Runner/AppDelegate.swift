import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    FlutterMethodChannel(
      name: "tips.live/network",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "reconnect" else { return result(FlutterMethodNotImplemented) }
      // Firestore has no public way to connect again at once. It does so when
      // the app comes to the foreground, and this is the message it listens to.
      // Flutter listens to the one of the scene, so it does not notice this one.
      NotificationCenter.default.post(
        name: UIApplication.willEnterForegroundNotification, object: UIApplication.shared)
      result(nil)
    }
  }
}
