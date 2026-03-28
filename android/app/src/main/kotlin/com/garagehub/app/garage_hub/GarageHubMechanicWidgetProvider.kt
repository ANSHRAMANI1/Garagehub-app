package com.garagehub.app.garage_hub

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class GarageHubMechanicWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    appWidgetIds.forEach { widgetId ->
      appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_jobs_list)

      val views =
          RemoteViews(context.packageName, R.layout.garage_hub_mechanic_widget).apply {
            val refreshIntent =
                HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("garagehubwidget://refresh"),
                )
            setOnClickPendingIntent(R.id.widget_refresh_button, refreshIntent)

            setTextViewText(
                R.id.widget_title,
                widgetData.getString("gh_widget_title", "Garage Hub"),
            )
            val launchIntent =
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            setOnClickPendingIntent(R.id.widget_title, launchIntent)
            setTextViewText(
                R.id.widget_subtitle,
                widgetData.getString("gh_widget_subtitle", ""),
            )
            setOnClickPendingIntent(R.id.widget_subtitle, launchIntent)

            val notice = widgetData.getString("gh_widget_notice", null)
            if (notice.isNullOrBlank()) {
              setViewVisibility(R.id.widget_notice, View.GONE)
            } else {
              setViewVisibility(R.id.widget_notice, View.VISIBLE)
              setTextViewText(R.id.widget_notice, notice)
            }

            val mode = widgetData.getString("gh_widget_mode", "notLoggedIn")
            val showJobs = mode == "mechanic"
            val jobsJson = widgetData.getString("gh_widget_jobs_json", "[]") ?: "[]"
            val hasJobs = jobsJson != "[]"
            setViewVisibility(
                R.id.widget_jobs_list,
                if (showJobs) View.VISIBLE else View.GONE,
            )
            setViewVisibility(
                R.id.widget_placeholder,
                if (!showJobs || !hasJobs) View.VISIBLE else View.GONE,
            )
            if (!showJobs) {
              setTextViewText(
                  R.id.widget_placeholder,
                  widgetData.getString("gh_widget_subtitle", "Open Garage Hub"),
              )
              setOnClickPendingIntent(R.id.widget_placeholder, launchIntent)
            } else if (!hasJobs) {
              setTextViewText(
                  R.id.widget_placeholder,
                  widgetData.getString("gh_widget_subtitle", "No assigned jobs"),
              )
            }

            val serviceIntent =
                Intent(context, GarageHubMechanicWidgetListService::class.java).apply {
                  putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                  data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                }
            setRemoteAdapter(R.id.widget_jobs_list, serviceIntent)
            setEmptyView(R.id.widget_jobs_list, R.id.widget_placeholder)

            val clickIntentTemplate =
                HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("garagehubwidget://collection"),
                )
            setPendingIntentTemplate(R.id.widget_jobs_list, clickIntentTemplate)
          }

      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }
}
