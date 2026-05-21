package com.seabird.fleet_management

import io.flutter.embedding.android.FlutterFragmentActivity


class MainActivity: FlutterFragmentActivity() {
    // ...

}

/*import android.content.Context
import androidx.annotation.NonNull // Import NonNull annotation from the correct package
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "fms_channel"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
                when (call.method) {
                    "clearCache" -> {
                        clearCache(applicationContext)
                        result.success(null)
                    }
                    "uninstallApp" -> {
                        uninstallApp(applicationContext)
                        result.success(null)
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
    }

    private fun clearCache(context: Context) {
        // Implement code to clear cache here
    }

    private fun uninstallApp(context: Context) {
        // Implement code to uninstall app here
    }
}*/
