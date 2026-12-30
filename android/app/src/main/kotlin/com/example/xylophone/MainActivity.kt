package com.example.xylophone

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val noteVibrator = NoteVibrator(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "xylophone/haptics")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "vibrate" -> {
                        noteVibrator.vibrate()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
