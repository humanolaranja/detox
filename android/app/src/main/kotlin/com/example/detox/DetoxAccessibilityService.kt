package com.example.detox

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray

class DetoxAccessibilityService : AccessibilityService() {

    // Minimum ms between successive blocker launches for the SAME package
    // (prevents rapid-fire launches while BlockerActivity is animating in)
    private var lastBlockedPackage: String = ""
    private var lastBlockedTime: Long = 0L
    private val launchCooldownMs: Long = 1500L

    override fun onServiceConnected() {
        super.onServiceConnected()
        val info = AccessibilityServiceInfo()
        info.eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                          AccessibilityEvent.TYPE_WINDOWS_CHANGED
        info.feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
        info.notificationTimeout = 50
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val eventType = event?.eventType ?: return
        if (eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED &&
            eventType != AccessibilityEvent.TYPE_WINDOWS_CHANGED) return

        val packageName = event.packageName?.toString() ?: return

        // Ignore our own app and system UI
        if (packageName == "com.example.detox") return
        if (packageName == "com.android.systemui") return

        // Small launch-cooldown to avoid double-firing during the Activity transition
        val now = System.currentTimeMillis()
        if (packageName == lastBlockedPackage && (now - lastBlockedTime) < launchCooldownMs) return

        if (isAppBlocked(packageName)) {
            lastBlockedPackage = packageName
            lastBlockedTime = now
            launchBlockerActivity(packageName)
        }
    }

    private fun isAppBlocked(packageName: String): Boolean {
        val prefs: SharedPreferences = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        // Check if user confirmed access via password (allow window)
        val allowUntil = prefs.getLong("detox_allow_until_$packageName", 0L)
        if (System.currentTimeMillis() < allowUntil) return false

        val json = prefs.getString("flutter.blocked_apps", null) ?: return false
        return try {
            val arr = JSONArray(json)
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                if (obj.getString("packageName") == packageName) return true
            }
            false
        } catch (e: Exception) {
            false
        }
    }

    private fun getAppName(packageName: String): String {
        return try {
            val pm = packageManager
            val appInfo = pm.getApplicationInfo(packageName, 0)
            pm.getApplicationLabel(appInfo).toString()
        } catch (e: Exception) {
            packageName
        }
    }

    private fun launchBlockerActivity(packageName: String) {
        val appName = getAppName(packageName)
        val intent = Intent(this, BlockerActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("blocked_package", packageName)
            putExtra("blocked_app_name", appName)
        }
        startActivity(intent)
    }

    override fun onInterrupt() {}
}
