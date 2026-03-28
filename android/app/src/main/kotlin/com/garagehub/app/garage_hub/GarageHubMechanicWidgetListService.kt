package com.garagehub.app.garage_hub

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService

private const val homeWidgetPreferences = "HomeWidgetPreferences"

class GarageHubMechanicWidgetListService : RemoteViewsService() {
  override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
    return GarageHubMechanicWidgetListFactory(applicationContext)
  }
}

private class GarageHubMechanicWidgetListFactory(
    private val context: Context,
) : RemoteViewsService.RemoteViewsFactory {

  private val jobs = mutableListOf<WidgetJob>()

  override fun onCreate() = Unit

  override fun onDataSetChanged() {
    jobs.clear()

    val prefs = context.getSharedPreferences(homeWidgetPreferences, Context.MODE_PRIVATE)
    for (index in 0 until 10) {
      val prefix = "gh_widget_job_$index"
      val id = prefs.getString("${prefix}_id", null)
      if (!id.isNullOrBlank()) {
        val actions =
            listOf(0, 1, 2).mapNotNull { actionIndex ->
              val label = prefs.getString("${prefix}_action_${actionIndex}_label", null)
              val type = prefs.getString("${prefix}_action_${actionIndex}_type", null)
              if (label.isNullOrBlank() || type.isNullOrBlank()) {
                null
              } else {
                WidgetAction(label = label, type = type)
              }
            }

        jobs.add(
            WidgetJob(
                id = id,
                summary = prefs.getString("${prefix}_summary", id) ?: id,
                status = prefs.getString("${prefix}_status", "") ?: "",
                expanded = prefs.getBoolean("${prefix}_expanded", false),
                actions = actions,
            ),
        )
      }
    }
  }

  override fun onDestroy() {
    jobs.clear()
  }

  override fun getCount(): Int = jobs.size

  override fun getViewAt(position: Int): RemoteViews? {
    if (position !in jobs.indices) {
      return null
    }

    val job = jobs[position]
    return RemoteViews(context.packageName, R.layout.garage_hub_mechanic_widget_job_item).apply {
      setTextViewText(R.id.job_item_number, job.summary)
      setTextViewText(R.id.job_item_status, job.status)
      setTextViewText(R.id.job_item_expand_indicator, if (job.expanded) "Hide" else "Open")

      val expandIntent = Intent().apply { data = Uri.parse("garagehubwidget://expand?jobId=${job.id}") }
      setOnClickFillInIntent(R.id.job_item_root, expandIntent)
      setOnClickFillInIntent(R.id.job_item_number, expandIntent)
      setOnClickFillInIntent(R.id.job_item_status, expandIntent)
      setOnClickFillInIntent(R.id.job_item_expand_indicator, expandIntent)

      setViewVisibility(
          R.id.job_item_actions_container,
          if (job.expanded) android.view.View.VISIBLE else android.view.View.GONE,
      )

      val buttonIds =
          listOf(
              R.id.job_item_action_0,
              R.id.job_item_action_1,
              R.id.job_item_action_2,
          )
      buttonIds.forEachIndexed { index, buttonId ->
        val action = job.actions.getOrNull(index)
        if (action == null || !job.expanded) {
          setViewVisibility(buttonId, android.view.View.GONE)
        } else {
          setViewVisibility(buttonId, android.view.View.VISIBLE)
          setTextViewText(buttonId, action.label)
          val actionIntent =
              Intent().apply {
                data = Uri.parse("garagehubwidget://action?jobId=${job.id}&type=${action.type}")
              }
          setOnClickFillInIntent(buttonId, actionIntent)
        }
      }
    }
  }

  override fun getLoadingView(): RemoteViews? = null

  override fun getViewTypeCount(): Int = 1

  override fun getItemId(position: Int): Long =
      jobs.getOrNull(position)?.id?.hashCode()?.toLong() ?: position.toLong()

  override fun hasStableIds(): Boolean = true
}

private data class WidgetJob(
    val id: String,
    val summary: String,
    val status: String,
    val expanded: Boolean,
    val actions: List<WidgetAction>,
)

private data class WidgetAction(
    val label: String,
    val type: String,
)
