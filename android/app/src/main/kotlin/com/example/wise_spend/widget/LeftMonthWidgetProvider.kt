package com.example.wise_spend.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews
import com.example.wise_spend.R

class LeftMonthWidgetProvider : AppWidgetProvider() {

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
                "widget_left_month_default",
                "money_widget_default"
            )
            val pal = WidgetThemeHelper.palette(context, payload)
            val views = RemoteViews(context.packageName, R.layout.left_month_widget_layout)

            val isMasked = payload.optBoolean("isMasked", false)
            val leftForMonth = payload.optString("leftForMonthDisplay", "Set Salary In Plan")
            val totalOutstanding = payload.optString("totalOutstandingDisplay", "₹0")

            views.setInt(R.id.left_month_root, "setBackgroundResource", pal.rootBgRes)
            views.setTextColor(R.id.left_month_title, pal.secondaryText)
            views.setTextColor(R.id.left_month_sub, pal.secondaryText)
            views.setTextColor(R.id.left_month_cc, pal.primaryText)

            if (isMasked) {
                views.setTextViewText(R.id.left_month_amount, "••••")
                views.setTextColor(R.id.left_month_amount, pal.primaryText)
                views.setTextViewText(R.id.left_month_cc, "CC Due: ••••")
            } else {
                views.setTextViewText(R.id.left_month_amount, leftForMonth)
                val isNegative = leftForMonth.startsWith("−") || leftForMonth.startsWith("-")
                views.setTextColor(
                    R.id.left_month_amount,
                    if (isNegative) pal.coralRed else pal.mintGreen
                )
                views.setTextViewText(R.id.left_month_cc, "CC Due: $totalOutstanding")
            }

            val pending = WidgetThemeHelper.deepLinkPendingIntent(
                context,
                appWidgetId * 10 + 6,
                "smsworkbench://plan"
            )
            views.setOnClickPendingIntent(R.id.left_month_root, pending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
