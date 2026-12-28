package com.mekedron.livetips

// FlutterFragmentActivity (not FlutterActivity) is required by local_auth
// for the biometric prompt.
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        ReconnectableChannels.register()
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tips.live/network")
            .setMethodCallHandler { call, result ->
                if (call.method != "reconnect") return@setMethodCallHandler result.notImplemented()
                ReconnectableChannels.reconnect()
                result.success(null)
            }
    }
}
