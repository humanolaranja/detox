package com.example.detox

import android.content.Context
import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Bundle

class BlockerActivity : FlutterActivity() {

    private val BLOCKER_CHANNEL = "com.example.detox/blocker"
    // Allow window duration after password confirmed: 5 minutes
    private val ALLOW_DURATION_MS = 5 * 60_000L

    // Set to true only when user enters the correct password
    private var accessConfirmed = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLOCKER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "confirmAccess" -> {
                    val packageName = call.argument<String>("packageName") ?: ""
                    try {
                        if (packageName.isNotEmpty()) {
                            // Mark access as confirmed so onPause won't kill the session
                            accessConfirmed = true

                            // Grant temporary allow window so the service doesn't re-block immediately
                            val allowUntil = System.currentTimeMillis() + ALLOW_DURATION_MS
                            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                            prefs.edit().putLong("detox_allow_until_$packageName", allowUntil).apply()

                            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
                            if (launchIntent != null) {
                                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                                startActivity(launchIntent)
                            }
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    } finally {
                        finishAndRemoveTask()
                    }
                }
                "dismiss" -> {
                    // Navigate to home screen first so Android doesn't return to the blocked app
                    val homeIntent = Intent(Intent.ACTION_MAIN).apply {
                        addCategory(Intent.CATEGORY_HOME)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(homeIntent)
                    finishAndRemoveTask()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Impede screenshots e gravações de tela nesta activity
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }

    /**
     * When the user navigates away (recents, home, switches app) WITHOUT having
     * confirmed the password, we immediately kill the BlockerActivity task.
     * This prevents the blocked app from being accessible via the recents screen.
     * The AccessibilityService will re-detect the blocked app and show the blocker again.
     */
    override fun onPause() {
        super.onPause()
        if (!accessConfirmed) {
            finishAndRemoveTask()
        }
    }

    override fun getCachedEngineId(): String? = null

    override fun getInitialRoute(): String {
        val packageName = intent?.getStringExtra("blocked_package") ?: ""
        val appName = intent?.getStringExtra("blocked_app_name") ?: packageName
        val encodedName = java.net.URLEncoder.encode(appName, "UTF-8")
        return "/blocker?package=$packageName&name=$encodedName"
    }
}
