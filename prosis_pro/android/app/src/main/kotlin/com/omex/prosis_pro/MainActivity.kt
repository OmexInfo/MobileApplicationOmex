package com.omex.prosis_pro

import android.database.ContentObserver
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.function.Consumer

class MainActivity : FlutterActivity() {

    private var secureDisplayChannel: MethodChannel? = null
    private var mediaObserver: ContentObserver? = null
    private var screenRecordingCallback: Consumer<Int>? = null

    private val mainHandler = Handler(Looper.getMainLooper())
    private var lastNotifyUptimeMs: Long = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        secureDisplayChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        )
    }

    override fun onStart() {
        super.onStart()
        if (Build.VERSION.SDK_INT >= 35) {
            registerScreenRecordingCallback()
        }
    }

    override fun onStop() {
        if (Build.VERSION.SDK_INT >= 35) {
            unregisterScreenRecordingCallback()
        }
        super.onStop()
    }

    override fun onResume() {
        super.onResume()
        registerScreenshotContentObserver()
    }

    override fun onPause() {
        unregisterScreenshotContentObserver()
        super.onPause()
    }

    private fun registerScreenRecordingCallback() {
        if (Build.VERSION.SDK_INT < 35) return
        val callback = Consumer<Int> { state ->
            if (state == WindowManager.SCREEN_RECORDING_STATE_VISIBLE) {
                notifyFlutterCaptureBlocked()
            }
        }
        screenRecordingCallback = callback
        try {
            @Suppress("NewApi")
            windowManager.addScreenRecordingCallback(mainExecutor, callback)
        } catch (_: Throwable) {
            screenRecordingCallback = null
        }
    }

    private fun unregisterScreenRecordingCallback() {
        val cb = screenRecordingCallback ?: return
        screenRecordingCallback = null
        if (Build.VERSION.SDK_INT < 35) return
        try {
            @Suppress("NewApi")
            windowManager.removeScreenRecordingCallback(cb)
        } catch (_: Throwable) {
            // ignore
        }
    }

    private fun registerScreenshotContentObserver() {
        if (mediaObserver != null) return
        mediaObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                super.onChange(selfChange, uri)
                if (uri != null) {
                    maybeNotifyScreenshot(uri)
                }
            }
        }
        contentResolver.registerContentObserver(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            true,
            mediaObserver!!,
        )
    }

    private fun unregisterScreenshotContentObserver() {
        mediaObserver?.let {
            contentResolver.unregisterContentObserver(it)
            mediaObserver = null
        }
    }

    private fun maybeNotifyScreenshot(uri: Uri) {
        mainHandler.post {
            try {
                val projection = arrayOf(
                    MediaStore.Images.Media.DATA,
                    MediaStore.Images.Media.RELATIVE_PATH,
                    MediaStore.Images.Media.DISPLAY_NAME,
                )
                contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
                    if (!cursor.moveToFirst()) return@post
                    val data = cursor.readString(MediaStore.Images.Media.DATA)
                    val rel = cursor.readString(MediaStore.Images.Media.RELATIVE_PATH)
                    val name = cursor.readString(MediaStore.Images.Media.DISPLAY_NAME)
                    val blob = listOfNotNull(data, rel, name).joinToString(" ")
                    if (blob.contains("screenshot", ignoreCase = true)) {
                        notifyFlutterCaptureBlocked()
                    }
                }
            } catch (_: Exception) {
                // ignore
            }
        }
    }

    private fun android.database.Cursor.readString(column: String): String? {
        val idx = getColumnIndex(column)
        if (idx < 0 || isNull(idx)) return null
        return getString(idx)
    }

    private fun notifyFlutterCaptureBlocked() {
        val now = android.os.SystemClock.uptimeMillis()
        if (now - lastNotifyUptimeMs < 2500L) return
        lastNotifyUptimeMs = now
        mainHandler.post {
            secureDisplayChannel?.invokeMethod(METHOD_CAPTURE_BLOCKED, null)
        }
    }

    companion object {
        private const val CHANNEL = "com.omex.prosis_pro/secure_display"
        private const val METHOD_CAPTURE_BLOCKED = "captureBlocked"
    }
}
