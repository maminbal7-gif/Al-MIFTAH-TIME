package com.almiftah.time

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

class AlMiftahWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val nextPrayer = prefs.getString("flutter.widget_next_prayer", "فجر — 05:40 AM")
        val currentClock = prefs.getString("flutter.widget_clock", "--:--")

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.al_miftah_widget)
            views.setTextViewText(R.id.widget_clock, currentClock)
            views.setTextViewText(R.id.widget_next_prayer, "اگلی نماز: $nextPrayer")
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
