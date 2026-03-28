package com.garagehub.app.garage_hub

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class GarageHubMechanicWidgetProvider : HomeWidgetProvider() {
  override fun onReceive(context: Context, intent: Intent) {
    val uri = intent.data
    when (uri?.host?.trim()?.lowercase()) {
      "action" -> {
        forwardToHomeWidgetBackground(context, uri)
        return
      }
      "refresh" -> {
        forwardToHomeWidgetBackground(context, uri)
        return
      }
      "open" -> {
        openInApp(context, uri)
        return
      }
    }

    super.onReceive(context, intent)
  }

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
            setTextViewText(
                R.id.widget_subtitle,
                widgetData.getString("gh_widget_subtitle", ""),
            )

            val notice = widgetData.getString("gh_widget_notice", null)
            if (notice.isNullOrBlank()) {
              setViewVisibility(R.id.widget_notice, View.GONE)
            } else {
              setViewVisibility(R.id.widget_notice, View.VISIBLE)
              setTextViewText(R.id.widget_notice, notice)
            }

            val mode = widgetData.getString("gh_widget_mode", "notLoggedIn")
            val showJobs = mode == "mechanic"
            val hasJobs =
                (widgetData.getString("gh_widget_jobs_json", "[]") ?: "[]") != "[]"

            setViewVisibility(R.id.widget_jobs_list, if (showJobs) View.VISIBLE else View.GONE)
            setViewVisibility(
                R.id.widget_placeholder,
                if (!showJobs || !hasJobs) View.VISIBLE else View.GONE,
            )

            if (!showJobs) {
              setTextViewText(
                  R.id.widget_placeholder,
                  widgetData.getString("gh_widget_subtitle", "Open Garage Hub"),
              )
              val launchIntent =
                  HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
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
            setPendingIntentTemplate(R.id.widget_jobs_list, buildCollectionClickTemplate(context))
          }

      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }

  private fun buildCollectionClickTemplate(context: Context): PendingIntent {
    val intent =
        Intent(context, GarageHubMechanicWidgetProvider::class.java).apply {
          action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
        }

    var flags = PendingIntent.FLAG_UPDATE_CURRENT
    flags =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
          flags or PendingIntent.FLAG_MUTABLE
        } else {
          flags or PendingIntent.FLAG_IMMUTABLE
        }

    return PendingIntent.getBroadcast(context, 201, intent, flags)
  }

  private fun forwardToHomeWidgetBackground(context: Context, uri: Uri) {
    val intent =
        Intent(context, HomeWidgetBackgroundReceiver::class.java).apply {
          action = "es.antonborri.home_widget.action.BACKGROUND"
          data = uri
        }
    context.sendBroadcast(intent)
  }

  private fun openInApp(context: Context, uri: Uri) {
    val launchIntent =
        Intent(context, MainActivity::class.java).apply {
          action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
          data = uri
          addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
    context.startActivity(launchIntent)
  }
}
