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
    let messenger = engineBridge.applicationRegistrar.messenger()
    let lifecycle = FlutterBasicMessageChannel(
      name: "flutter/lifecycle", binaryMessenger: messenger,
      codec: FlutterStringCodec.sharedInstance())
    FlutterMethodChannel(
      name: "tips.live/network", binaryMessenger: messenger
    ).setMethodCallHandler { call, result in
      guard call.method == "reconnect" else { return result(FlutterMethodNotImplemented) }
      // Firestore has no public way to connect again at once. It does so when
      // the app comes to the foreground, and this is the message it listens to.
      // Flutter listens to it, too. In the background it would draw again, where
      // iOS forbids it, and the real return sends the message anyway.
      let app = UIApplication.shared
      guard app.applicationState != .background else { return result(nil) }
      NotificationCenter.default.post(
        name: UIApplication.willEnterForegroundNotification, object: app)
      // Flutter now takes the app for inactive, as on a real return, and waits
      // for the message that it is active again. iOS will not send that one.
      if app.applicationState == .active {
        lifecycle.sendMessage("AppLifecycleState.resumed")
      }
      result(nil)
    }
  }
}
