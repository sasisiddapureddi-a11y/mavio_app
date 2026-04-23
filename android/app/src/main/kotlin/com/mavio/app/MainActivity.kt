package com.mavio.app

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "com.mavio.app/wallpaper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                if (call.method == "setWallpaper") {
                    val path = call.argument<String>("path") ?: run {
                        result.error("INVALID_ARG", "path is required", null)
                        return@setMethodCallHandler
                    }
                    val which = call.argument<Int>("which") ?: WallpaperManager.FLAG_SYSTEM
                    try {
                        val bitmap = BitmapFactory.decodeFile(path)
                        val wm = WallpaperManager.getInstance(applicationContext)
                        wm.setBitmap(bitmap, null, true, which)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WALLPAPER_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
