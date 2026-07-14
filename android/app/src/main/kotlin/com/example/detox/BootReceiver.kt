package com.example.detox

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // On boot, the AccessibilityService will be re-enabled automatically
        // if the user had previously granted it. Nothing special needed here.
    }
}
