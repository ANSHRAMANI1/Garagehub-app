package com.garagehub.app.garage_hub

import android.appwidget.AppWidgetManager
import android.content.Context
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
            setViewVisibility(
                R.id.widget_jobs_container,
                if (showJobs) View.VISIBLE else View.GONE,
            )
            setViewVisibility(
                R.id.widget_placeholder,
                if (showJobs) View.GONE else View.VISIBLE,
            )
            if (!showJobs) {
              setTextViewText(
                  R.id.widget_placeholder,
                  widgetData.getString("gh_widget_subtitle", "Open Garage Hub"),
              )
              val launchIntent =
                  HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
              setOnClickPendingIntent(R.id.widget_placeholder, launchIntent)
            }

            bindJobSlot(context, widgetData, 0)
            bindJobSlot(context, widgetData, 1)
            bindJobSlot(context, widgetData, 2)
          }

      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }

  private fun RemoteViews.bindJobSlot(
      context: Context,
      widgetData: SharedPreferences,
      index: Int,
  ) {
    val prefix = "gh_widget_job_$index"
    val containerId =
        when (index) {
          0 -> R.id.job_0_container
          1 -> R.id.job_1_container
          else -> R.id.job_2_container
        }
    val summaryId =
        when (index) {
          0 -> R.id.job_0_summary
          1 -> R.id.job_1_summary
          else -> R.id.job_2_summary
        }
    val statusId =
        when (index) {
          0 -> R.id.job_0_status
          1 -> R.id.job_1_status
          else -> R.id.job_2_status
        }
    val actionsContainerId =
        when (index) {
          0 -> R.id.job_0_actions
          1 -> R.id.job_1_actions
          else -> R.id.job_2_actions
        }
    val expandIndicatorId =
        when (index) {
          0 -> R.id.job_0_expand_indicator
          1 -> R.id.job_1_expand_indicator
          else -> R.id.job_2_expand_indicator
        }
    val buttonIds =
        when (index) {
          0 -> listOf(R.id.job_0_action_0, R.id.job_0_action_1, R.id.job_0_action_2)
          1 -> listOf(R.id.job_1_action_0, R.id.job_1_action_1, R.id.job_1_action_2)
          else -> listOf(R.id.job_2_action_0, R.id.job_2_action_1, R.id.job_2_action_2)
        }
    val viewInAppButtonId =
        when (index) {
          0 -> R.id.job_0_view_in_app
          1 -> R.id.job_1_view_in_app
          else -> R.id.job_2_view_in_app
        }

    val jobId = widgetData.getString("${prefix}_id", null)
    if (jobId.isNullOrBlank()) {
      setViewVisibility(containerId, View.GONE)
      return
    }

    setViewVisibility(containerId, View.VISIBLE)
    setTextViewText(
        summaryId,
        widgetData.getString("${prefix}_summary", "Unknown Job"),
    )
    setTextViewText(
        statusId,
        widgetData.getString("${prefix}_status", ""),
    )

    val expandIntent =
        HomeWidgetBackgroundIntent.getBroadcast(
            context,
            Uri.parse("garagehubwidget://expand?jobId=$jobId"),
        )
    setOnClickPendingIntent(containerId, expandIntent)
    setOnClickPendingIntent(summaryId, expandIntent)
    setOnClickPendingIntent(statusId, expandIntent)

    val isExpanded = widgetData.getBoolean("${prefix}_expanded", false)
    setViewVisibility(actionsContainerId, if (isExpanded) View.VISIBLE else View.GONE)
    setTextViewText(expandIndicatorId, if (isExpanded) "Hide" else "Open")

    val launchIntent =
        HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("garagehubwidget://open?jobId=$jobId"),
        )
    setOnClickPendingIntent(viewInAppButtonId, launchIntent)

    buttonIds.forEachIndexed { actionIndex, buttonId ->
      val label = widgetData.getString("${prefix}_action_${actionIndex}_label", null)
      val type = widgetData.getString("${prefix}_action_${actionIndex}_type", null)
      if (label.isNullOrBlank() || type.isNullOrBlank()) {
        setViewVisibility(buttonId, View.GONE)
      } else {
        setViewVisibility(buttonId, View.VISIBLE)
        setTextViewText(buttonId, label)
        val actionIntent =
            HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("garagehubwidget://action?jobId=$jobId&type=$type"),
            )
        setOnClickPendingIntent(buttonId, actionIntent)
      }
    }
  }
}
