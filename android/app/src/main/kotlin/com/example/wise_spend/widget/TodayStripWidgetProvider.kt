package com.example.wise_spend.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews
import com.example.wise_spend.R

class TodayStripWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateWidget(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val payload = WidgetThemeHelper.loadPayload(
                context,
                "money_widget_$appWidgetId",
                "widget_today_strip_default",
                "money_widget_default"
            )
            val pal = WidgetThemeHelper.palette(context, payload)
            val views = RemoteViews(context.packageName, R.layout.today_strip_widget_layout)

            val isMasked = payload.optBoolean("isMasked", false)
            val isOverToday = payload.optBoolean("isOverToday", false)
            val todayDisplay = payload.optString("todayDisplay", "₹0")
            val todaySplit = payload.optString("todaySplitDisplay", "₹0 Card · ₹0 UPI")
            val paceDelta = payload.optString("todayPaceDeltaDisplay", "On Track")

            views.setInt(R.id.today_strip_root, "setBackgroundResource", pal.rootBgRes)
            views.setTextColor(R.id.today_strip_label, pal.secondaryText)
            views.setTextColor(R.id.today_strip_split, pal.secondaryText)

            if (isMasked) {
                views.setTextViewText(R.id.today_strip_amount, "••••")
                views.setTextColor(R.id.today_strip_amount, pal.primaryText)
                views.setTextViewText(
                    R.id.today_strip_split,
                    payload.optString("remainingDisplay", "Balances Hidden")
                )
                views.setTextViewText(
                    R.id.today_strip_badge,
                    payload.optString("limitStatus", "Hidden")
                )
                views.setInt(R.id.today_strip_badge, "setBackgroundResource", R.drawable.widget_pill_neutral)
                views.setTextColor(R.id.today_strip_badge, pal.secondaryText)
            } else {
                val todayCombined = payload.optLong("todayCombinedSpendPaise", 0L)
                views.setTextViewText(R.id.today_strip_amount, todayDisplay)
                views.setTextColor(
                    R.id.today_strip_amount,
                    if (todayCombined > 0L) pal.coralRed else pal.mintGreen
                )
                views.setTextViewText(R.id.today_strip_split, todaySplit)
                views.setTextViewText(R.id.today_strip_badge, paceDelta)
                views.setInt(
                    R.id.today_strip_badge,
                    "setBackgroundResource",
                    if (isOverToday) R.drawable.widget_pill_red else R.drawable.widget_pill_mint
                )
                views.setTextColor(
                    R.id.today_strip_badge,
                    if (isOverToday) pal.coralRed else pal.mintGreen
                )
            }

            val pending = WidgetThemeHelper.deepLinkPendingIntent(
                context,
                appWidgetId * 10 + 5,
                "smsworkbench://today"
            )
            views.setOnClickPendingIntent(R.id.today_strip_root, pending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
