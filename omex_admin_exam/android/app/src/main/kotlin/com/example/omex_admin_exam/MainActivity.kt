package com.example.omex_admin_exam

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager

            // If the app is already in lock task mode, stop it first
            if (activityManager.isInLockTaskMode) {
                stopLockTask()
            }

            // Start lock task mode (screen pinning)
            startLockTask()
        }
    }
}
