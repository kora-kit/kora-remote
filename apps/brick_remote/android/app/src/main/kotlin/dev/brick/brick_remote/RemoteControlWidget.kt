package dev.brick.brick_remote

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class RemoteControlWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = render(context, widgetData)
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }

    private fun render(context: Context, data: SharedPreferences): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.remote_control_widget)
        val title = data.getString(TITLE, null)
        val keys = data.getString(KEYS, null).orEmpty().split(',').toSet()
        val status = data.getString(STATUS, null).orEmpty()
        views.setTextViewText(R.id.control_title, title ?: context.getString(R.string.control_waiting))
        views.setTextViewText(R.id.control_status, status)
        views.setViewVisibility(R.id.control_status, if (status.isEmpty()) View.GONE else View.VISIBLE)
        views.setOnClickPendingIntent(
            R.id.control_title,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        BUTTONS.forEach { (id, key) ->
            views.setViewVisibility(id, if (key in keys) View.VISIBLE else View.GONE)
            views.setOnClickPendingIntent(id, HomeWidgetBackgroundIntent.getBroadcast(context, press(key)))
        }
        return views
    }

    companion object {
        private const val TITLE = "title"
        private const val KEYS = "keys"
        private const val STATUS = "status"

        private val BUTTONS = listOf(
            R.id.control_power to "power_toggle",
            R.id.control_volume_down to "volume_down",
            R.id.control_volume_up to "volume_up",
            R.id.control_mute to "mute",
            R.id.control_play_pause to "play_pause",
        )

        fun press(key: String): Uri = Uri.parse("brickremote://press?key=$key")
    }
}
