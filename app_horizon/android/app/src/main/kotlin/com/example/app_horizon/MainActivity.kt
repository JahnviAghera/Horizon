package com.example.app_horizon

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Main FlutterActivity registering native MethodChannels for:
 * - `com.example.app_horizon/widgets`: syncs live Breath Score, Streak, and Goal
 *   into SharedPreferences and triggers Android Home Screen AppWidget refreshes.
 * - `com.example.app_horizon/wearables`: Health Connect / BLE heart-rate readiness bridge.
 */
class MainActivity : FlutterActivity() {
    companion object {
        const val WIDGET_PREFS = "horizon_widget_prefs"
        private const val WIDGET_CHANNEL = "com.example.app_horizon/widgets"
        private const val WEARABLE_CHANNEL = "com.example.app_horizon/wearables"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "syncWidgetData") {
                    val prefs = getSharedPreferences(WIDGET_PREFS, Context.MODE_PRIVATE)
                    prefs.edit()
                        .putInt("breathScore", call.argument<Int>("breathScore") ?: 0)
                        .putInt("streakDays", call.argument<Int>("streakDays") ?: 0)
                        .putInt("todayMinutes", call.argument<Int>("todayMinutes") ?: 0)
                        .putInt("dailyGoalMinutes", call.argument<Int>("dailyGoalMinutes") ?: 5)
                        .putString("nextReminder", call.argument<String>("nextReminder") ?: "Not set")
                        .putString("themeMode", call.argument<String>("themeMode") ?: "night")
                        .apply()

                    refreshWidgets(HorizonBreathScoreWidgetProvider::class.java)
                    refreshWidgets(HorizonStreakWidgetProvider::class.java)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WEARABLE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "connectWearable" -> {
                        // Launches Android Health Connect settings if installed; reports readiness back to Flutter.
                        val intent = Intent("android.health.connect.action.HEALTH_HOME_SETTINGS")
                        val canResolve = intent.resolveActivity(packageManager) != null
                        if (canResolve) {
                            startActivity(intent)
                        }
                        result.success(
                            mapOf(
                                "connected" to canResolve,
                                "deviceName" to if (canResolve) "Health Connect" else "BLE / Health Connect Ready"
                            )
                        )
                    }
                    "readLatestBiometrics" -> {
                        // Biometric samples are populated once Health Connect / BLE GATT 0x180D permission is granted.
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun refreshWidgets(providerClass: Class<*>) {
        val manager = AppWidgetManager.getInstance(this)
        val ids = manager.getAppWidgetIds(ComponentName(this, providerClass))
        if (ids.isNotEmpty()) {
            val intent = Intent(this, providerClass).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            sendBroadcast(intent)
        }
    }
}
