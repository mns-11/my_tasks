package com.example.getx

import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.getx/notifications"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GeneratedPluginRegistrant.registerWith(flutterEngine)

        // Set up method channel for notification actions
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                "getInitialNotification" -> {
                    handleInitialNotification(result)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        intent?.let {
            if (it.action == Intent.ACTION_MAIN) {
                // Handle notification tap when app is in background/closed
                it.extras?.let { bundle ->
                    // Handle notification data here
                    val notificationData = bundle.getString("notification_data")
                    notificationData?.let { data ->
                        // Process the notification data
                    }
                }
            }
        }
    }

    private fun handleInitialNotification(result: MethodChannel.Result) {
        // Handle initial notification if the app was opened from a notification
        if (intent?.action == Intent.ACTION_MAIN) {
            intent.extras?.let { bundle ->
                result.success(bundle.getString("notification_data"))
                return@handleInitialNotification
            }
        }
        result.success(null)
    }

    companion object {
        // Check if notifications are enabled
        fun areNotificationsEnabled(): Boolean {
            return NotificationManagerCompat.from(applicationContext).areNotificationsEnabled()
        }

        // Request notification permission (for Android 13+)
        fun requestNotificationPermission() {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                // Request the POST_NOTIFICATIONS permission
                // This will show the system permission dialog
                // You should handle the permission result in onRequestPermissionsResult
            }
        }
    }
}
