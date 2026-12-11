package com.example.app_horizon

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Native Android Home Screen AppWidget displaying the user's latest Breath Score & daily minutes. */
class HorizonBreathScoreWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences(MainActivity.WIDGET_PREFS, Context.MODE_PRIVATE)
        val score = prefs.getInt("breathScore", 0)
        val todayMinutes = prefs.getInt("todayMinutes", 0)
        val goalMinutes = prefs.getInt("dailyGoalMinutes", 5)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.horizon_breath_score_widget).apply {
                setTextViewText(R.id.widget_score_value, if (score > 0) "$score" else "--")
                setTextViewText(R.id.widget_goal_text, "$todayMinutes / $goalMinutes min today")
                val launchIntent = Intent(context, MainActivity::class.java)
                val pending = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
