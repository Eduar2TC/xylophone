package com.example.xylophone

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "xylophone/haptics")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isEnabled" -> result.success(isHapticFeedbackEnabled())
                    else -> result.notImplemented()
                }
            }
    }

    // Obsoleto desde Android 13, pero el sistema lo sigue manteniendo al día.
    @Suppress("DEPRECATION")
    private fun isHapticFeedbackEnabled(): Boolean =
        Settings.System.getInt(contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) != 0
}
