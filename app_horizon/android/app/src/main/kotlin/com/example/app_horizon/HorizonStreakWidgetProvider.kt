package com.example.app_horizon

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Native Android Home Screen AppWidget displaying the user's active Streak & next reminder. */
class HorizonStreakWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences(MainActivity.WIDGET_PREFS, Context.MODE_PRIVATE)
        val streak = prefs.getInt("streakDays", 0)
        val nextReminder = prefs.getString("nextReminder", "Not set") ?: "Not set"

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.horizon_streak_widget).apply {
                setTextViewText(R.id.widget_streak_value, "$streak")
                setTextViewText(R.id.widget_reminder_text, "Next: $nextReminder")
                val launchIntent = Intent(context, MainActivity::class.java)
                val pending = PendingIntent.getActivity(
                    context,
                    1,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_streak_root, pending)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
