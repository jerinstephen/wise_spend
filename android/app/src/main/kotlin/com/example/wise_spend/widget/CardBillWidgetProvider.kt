package com.example.wise_spend.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews
import com.example.wise_spend.R

class CardBillWidgetProvider : AppWidgetProvider() {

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
                "widget_card_bill_default",
                "money_widget_default"
            )
            val pal = WidgetThemeHelper.palette(context, payload)
            val views = RemoteViews(context.packageName, R.layout.card_bill_widget_layout)

            val isMasked = payload.optBoolean("isMasked", false)
            val isEmpty = payload.optBoolean("isEmptyCardState", false)
            val cardScope = payload.optString("cardScopeShort", "Card")
            val billIn = payload.optString("billInLabel", "19 Days")
            val closeDate = payload.optString("billCloseDateLabel", "")
            val outstanding = payload.optString("totalOutstandingDisplay", "₹0")
            val billed = payload.optString("billedDisplay", "₹0")
            val unbilled = payload.optString("unbilledDisplay", "₹0")
            val billedWeight = payload.optInt("cardBilledWeight", 0).coerceIn(0, 100)
            val planLimit = payload.optString("cardPlanLimitDisplay", "No Limit")
            val planLeft = payload.optString("cardPlanLeftDisplay", "Set Limit")
            val planOver = payload.optBoolean("cardPlanOver", false)

            views.setInt(R.id.card_bill_root, "setBackgroundResource", pal.rootBgRes)
            views.setTextColor(R.id.card_bill_header, pal.secondaryText)
            views.setTextColor(R.id.card_bill_due, pal.primaryText)
            views.setTextColor(R.id.card_bill_plan_spent, pal.secondaryText)

            if (isMasked) {
                views.setTextViewText(R.id.card_bill_header, "Outstanding · $cardScope")
                views.setTextViewText(R.id.card_bill_due, "Hidden")
                views.setTextViewText(R.id.card_bill_outstanding, "••••")
                views.setTextColor(R.id.card_bill_outstanding, pal.primaryText)
                views.setProgressBar(R.id.card_bill_progress, 100, 0, false)
                views.setInt(R.id.card_bill_progress, "setSecondaryProgress", 0)
                views.setTextViewText(R.id.card_bill_billed, "● Billed ••••")
                views.setTextViewText(R.id.card_bill_unbilled, "● Unbilled ••••")
                views.setTextViewText(
                    R.id.card_bill_plan_spent,
                    payload.optString("remainingDisplay", "Balances Hidden")
                )
                views.setTextViewText(R.id.card_bill_plan_left, "••••")
                views.setTextColor(R.id.card_bill_plan_left, pal.secondaryText)
            } else if (isEmpty) {
                views.setTextViewText(R.id.card_bill_header, "Credit Cards")
                views.setTextViewText(R.id.card_bill_due, "Set Up")
                views.setTextViewText(R.id.card_bill_outstanding, "No Cards")
                views.setTextColor(R.id.card_bill_outstanding, pal.secondaryText)
                views.setProgressBar(R.id.card_bill_progress, 100, 0, false)
                views.setInt(R.id.card_bill_progress, "setSecondaryProgress", 0)
                views.setTextViewText(R.id.card_bill_billed, "Restore Or Add In Accounts")
                views.setTextViewText(R.id.card_bill_unbilled, "")
                views.setTextViewText(R.id.card_bill_plan_spent, "No Visible Cards")
                views.setTextViewText(R.id.card_bill_plan_left, "Set Up")
                views.setTextColor(R.id.card_bill_plan_left, pal.secondaryText)
            } else {
                views.setTextViewText(R.id.card_bill_header, "Outstanding · $cardScope")
                val dueText = if (closeDate.isNotEmpty()) "Bill In $billIn · $closeDate" else "Bill In $billIn"
                views.setTextViewText(R.id.card_bill_due, dueText)
                views.setTextViewText(R.id.card_bill_outstanding, outstanding)
                views.setTextColor(R.id.card_bill_outstanding, pal.coralRed)
                views.setProgressBar(R.id.card_bill_progress, 100, billedWeight, false)
                views.setInt(R.id.card_bill_progress, "setSecondaryProgress", 100)
                views.setTextViewText(R.id.card_bill_billed, "● Billed $billed")
                views.setTextColor(R.id.card_bill_billed, pal.coralRed)
                views.setTextViewText(R.id.card_bill_unbilled, "● Unbilled $unbilled")
                views.setTextColor(R.id.card_bill_unbilled, pal.softPink)
                val planText = if (planLimit == "No Limit") {
                    "Card Plan $unbilled"
                } else {
                    "Card Plan $unbilled of $planLimit"
                }
                views.setTextViewText(R.id.card_bill_plan_spent, planText)
                views.setTextViewText(R.id.card_bill_plan_left, planLeft)
                views.setTextColor(
                    R.id.card_bill_plan_left,
                    if (planOver) pal.coralRed else pal.secondaryText
                )
            }

            val pending = WidgetThemeHelper.deepLinkPendingIntent(
                context,
                appWidgetId * 10 + 4,
                "smsworkbench://accounts"
            )
            views.setOnClickPendingIntent(R.id.card_bill_root, pending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
