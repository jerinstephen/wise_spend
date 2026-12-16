package com.example.wise_spend.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews
import com.example.wise_spend.MainActivity
import com.example.wise_spend.R
import org.json.JSONObject

class MoneyWidgetProvider : AppWidgetProvider() {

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
        private const val HOME_WIDGET_PREFS = "HomeWidgetPreferences"

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(HOME_WIDGET_PREFS, Context.MODE_PRIVATE)
            val rawJson = prefs.getString("money_widget_$appWidgetId", null)
                ?: prefs.getString("money_widget_default", null)

            val payload = if (!rawJson.isNullOrEmpty()) {
                try {
                    JSONObject(rawJson)
                } catch (_: Exception) {
                    JSONObject()
                }
            } else {
                JSONObject()
            }

            val views = RemoteViews(context.packageName, R.layout.money_widget_layout)

            val isMasked = payload.optBoolean("isMasked", false)
            val themeMode = payload.optString("themeMode", "system")
            val systemDark = (context.resources.configuration.uiMode and
                Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES
            val isDark = themeMode == "dark" || themeMode == "amoled" ||
                (themeMode == "system" && systemDark)
            val isAmoled = themeMode == "amoled"

            val bgColor = when {
                isAmoled -> Color.BLACK
                isDark -> Color.parseColor("#141218")
                else -> Color.WHITE
            }
            val primaryText = if (isDark) Color.parseColor("#E6E0E9") else Color.parseColor("#1C1B1F")
            val secondaryText = if (isDark) Color.parseColor("#CAC4D0") else Color.parseColor("#49454F")
            val debtRed = if (isDark) Color.parseColor("#FF8A80") else Color.parseColor("#B3261E")
            val okTeal = if (isDark) Color.parseColor("#56D4BE") else Color.parseColor("#0F6B5B")
            val warnAmber = if (isDark) Color.parseColor("#FFB74D") else Color.parseColor("#B26A00")

            views.setInt(R.id.widget_root, "setBackgroundColor", bgColor)
            views.setTextColor(R.id.widget_header_date, primaryText)
            views.setTextColor(R.id.widget_today_label, secondaryText)
            views.setTextColor(R.id.widget_today_split, secondaryText)
            views.setTextColor(R.id.widget_unbilled, secondaryText)
            views.setTextColor(R.id.widget_period_spend, primaryText)
            views.setTextColor(R.id.widget_bill_in, primaryText)
            views.setTextColor(R.id.widget_bank_balance, primaryText)

            val headerDate = payload.optString("headerDateLabel", "Today")
            val limitStatus = payload.optString("limitStatus", "No Limit")
            val todayDisplay = payload.optString("todayDisplay", "₹0")
            val todayCombinedPaise = payload.optLong("todayCombinedSpendPaise", 0L)
            val todaySplitDisplay = payload.optString("todaySplitDisplay", "Card ₹0 · UPI ₹0")
            val unbilledDisplay = payload.optString("unbilledDisplay", "₹0")
            val periodSpend = payload.optString("periodSpendDisplay", "₹0")
            val limitDisplay = payload.optString("limitDisplay", "No Limit")
            val remainingDisplay = payload.optString("remainingDisplay", "Set Monthly Limit")
            val isOverLimit = payload.optBoolean("isOverLimit", false)
            val progress = (payload.optDouble("progressRatio", 0.0) * 100.0).toInt().coerceIn(0, 100)
            val billInLabel = payload.optString("billInLabel", "19 Days")
            val bankBalanceDisplay = payload.optString("bankBalanceDisplay", "Unavailable")
            val lowBalanceAlert = !isMasked && payload.optBoolean("lowBalanceAlert", false)

            views.setTextViewText(R.id.widget_header_date, headerDate)
            views.setTextViewText(R.id.widget_limit_status, limitStatus)
            views.setTextColor(
                R.id.widget_limit_status,
                when (limitStatus) {
                    "Over Limit" -> debtRed
                    "Near Limit" -> warnAmber
                    "Locked" -> secondaryText
                    else -> okTeal
                }
            )

            views.setTextViewText(R.id.widget_today_amount, todayDisplay)
            views.setTextColor(
                R.id.widget_today_amount,
                if (!isMasked && todayCombinedPaise > 0L) debtRed else primaryText
            )
            views.setTextViewText(R.id.widget_today_split, todaySplitDisplay)
            views.setTextViewText(R.id.widget_unbilled, "Unbilled Card: $unbilledDisplay")

            val progressHeader = if (limitDisplay == "No Limit") {
                "Period: $periodSpend"
            } else {
                "$periodSpend / $limitDisplay"
            }
            views.setTextViewText(R.id.widget_period_spend, progressHeader)
            views.setTextViewText(
                R.id.widget_remaining,
                if (isOverLimit && !isMasked) "$remainingDisplay •" else remainingDisplay
            )
            views.setTextColor(
                R.id.widget_remaining,
                if (isOverLimit && !isMasked) debtRed else primaryText
            )
            views.setProgressBar(R.id.widget_progress_bar, 100, if (isMasked) 0 else progress, false)

            views.setTextViewText(R.id.widget_bill_in, billInLabel)
            views.setTextViewText(R.id.widget_bank_balance, bankBalanceDisplay)
            views.setTextViewText(
                R.id.widget_balance_label,
                if (lowBalanceAlert) "● Low Balance" else "Bank Balance"
            )
            views.setTextColor(
                R.id.widget_balance_label,
                if (lowBalanceAlert) debtRed else secondaryText
            )

            // Deep link body -> smsworkbench://today
            val todayIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("smsworkbench://today")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val todayPending = PendingIntent.getActivity(
                context,
                appWidgetId * 10 + 1,
                todayIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_spending_section, todayPending)
            views.setOnClickPendingIntent(R.id.widget_footer_section, todayPending)

            // Deep link progress -> config when no limit, else smsworkbench://plan
            val progressPending = if (limitDisplay == "No Limit" && !isMasked) {
                val cfgIntent = Intent(context, MoneyWidgetConfigActivity::class.java).apply {
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                PendingIntent.getActivity(
                    context,
                    appWidgetId * 10 + 2,
                    cfgIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            } else {
                val planIntent = Intent(context, MainActivity::class.java).apply {
                    action = Intent.ACTION_VIEW
                    data = Uri.parse("smsworkbench://plan")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                PendingIntent.getActivity(
                    context,
                    appWidgetId * 10 + 3,
                    planIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            }
            views.setOnClickPendingIntent(R.id.widget_progress_section, progressPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
