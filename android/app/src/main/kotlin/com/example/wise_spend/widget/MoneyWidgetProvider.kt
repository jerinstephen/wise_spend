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

internal object WidgetThemeHelper {
    const val HOME_WIDGET_PREFS = "HomeWidgetPreferences"

    data class Palette(
        val isDark: Boolean,
        val rootBgRes: Int,
        val subcardBgRes: Int,
        val primaryText: Int,
        val secondaryText: Int,
        val coralRed: Int,
        val softPink: Int,
        val mintGreen: Int,
    )

    fun loadPayload(context: Context, vararg keys: String): JSONObject {
        val prefs = context.getSharedPreferences(HOME_WIDGET_PREFS, Context.MODE_PRIVATE)
        for (key in keys) {
            val raw = prefs.getString(key, null)
            if (!raw.isNullOrEmpty()) {
                try {
                    return JSONObject(raw)
                } catch (_: Exception) {
                }
            }
        }
        return JSONObject()
    }

    fun palette(context: Context, payload: JSONObject): Palette {
        val themeMode = payload.optString("themeMode", "system")
        val systemDark = (context.resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES
        val isDark = themeMode == "dark" || themeMode == "amoled" ||
            (themeMode == "system" && systemDark)
        val isAmoled = themeMode == "amoled"

        return if (isDark) {
            Palette(
                isDark = true,
                rootBgRes = if (isAmoled) R.drawable.widget_bg_amoled else R.drawable.widget_bg_dark,
                subcardBgRes = R.drawable.widget_subcard_dark,
                primaryText = Color.parseColor("#F4EFF6"),
                secondaryText = Color.parseColor("#A29BA9"),
                coralRed = Color.parseColor("#E06C6C"),
                softPink = Color.parseColor("#E6C2D0"),
                mintGreen = Color.parseColor("#64D2A0"),
            )
        } else {
            Palette(
                isDark = false,
                rootBgRes = R.drawable.widget_bg_light,
                subcardBgRes = R.drawable.widget_subcard_light,
                primaryText = Color.parseColor("#1C1B1F"),
                secondaryText = Color.parseColor("#5D5866"),
                coralRed = Color.parseColor("#B3261E"),
                softPink = Color.parseColor("#C25E7D"),
                mintGreen = Color.parseColor("#147A58"),
            )
        }
    }

    fun deepLinkPendingIntent(
        context: Context,
        requestCode: Int,
        route: String
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse(route)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}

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
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val payload = WidgetThemeHelper.loadPayload(
                context,
                "money_widget_$appWidgetId",
                "money_widget_default"
            )
            val pal = WidgetThemeHelper.palette(context, payload)
            val views = RemoteViews(context.packageName, R.layout.money_widget_layout)

            val isMasked = payload.optBoolean("isMasked", false)
            val headerDate = payload.optString("headerDateLabel", "Today")
            val statusPill = payload.optString(
                "todayStatusPill",
                payload.optString("limitStatus", "On Track")
            )
            val isOverToday = payload.optBoolean("isOverToday", false)
            val isOverLimit = payload.optBoolean("isOverLimit", false)
            val todayDisplay = payload.optString("todayDisplay", "₹0")
            val todaySplitDisplay = payload.optString("todaySplitDisplay", "₹0 Card · ₹0 UPI")
            val dailyAllowed = payload.optString("dailyPaceAllowedDisplay", "")
            val periodSpend = payload.optString("periodSpendDisplay", "₹0")
            val limitDisplay = payload.optString("limitDisplay", "No Limit")
            val remainingDisplay = payload.optString("remainingDisplay", "Set Monthly Limit")
            val progress = (payload.optDouble("progressRatio", 0.0) * 100.0).toInt().coerceIn(0, 100)
            val freeAfterBills = payload.optString("freeAfterBillsDisplay", "Unavailable")
            val freePositive = payload.optBoolean("freeAfterBillsPositive", true)
            val spentSinceBill = payload.optString("spentSinceBillDisplay", "₹0")
            val billInLabel = payload.optString("billInLabel", "19 Days")
            val billCloseDate = payload.optString("billCloseDateLabel", "")
            val salaryInDays = payload.optString("salaryInDaysLabel", "Set Payday")
            val salaryDate = payload.optString("salaryDateLabel", "")

            views.setInt(R.id.widget_root, "setBackgroundResource", pal.rootBgRes)
            views.setInt(R.id.widget_subcard_free, "setBackgroundResource", pal.subcardBgRes)
            views.setInt(R.id.widget_subcard_bill, "setBackgroundResource", pal.subcardBgRes)

            views.setTextColor(R.id.widget_header_date, pal.primaryText)
            views.setTextColor(R.id.widget_today_split, pal.secondaryText)
            views.setTextColor(R.id.widget_free_label, pal.secondaryText)
            views.setTextColor(R.id.widget_bill_spend_label, pal.secondaryText)
            views.setTextColor(R.id.widget_bill_title, pal.secondaryText)
            views.setTextColor(R.id.widget_salary_title, pal.secondaryText)
            views.setTextColor(R.id.widget_bill_in, pal.primaryText)
            views.setTextColor(R.id.widget_salary_in, pal.primaryText)

            views.setTextViewText(R.id.widget_header_date, headerDate)
            views.setTextViewText(R.id.widget_limit_status, statusPill)

            val pillBg = when {
                isMasked -> R.drawable.widget_pill_neutral
                isOverToday || statusPill == "Over Limit" || statusPill == "Over Today" ->
                    R.drawable.widget_pill_red
                else -> R.drawable.widget_pill_mint
            }
            val pillFg = when {
                isMasked -> pal.secondaryText
                isOverToday || statusPill == "Over Limit" || statusPill == "Over Today" ->
                    pal.coralRed
                else -> pal.mintGreen
            }
            views.setInt(R.id.widget_limit_status, "setBackgroundResource", pillBg)
            views.setTextColor(R.id.widget_limit_status, pillFg)

            if (isMasked) {
                views.setTextViewText(R.id.widget_today_amount, "••••")
                views.setTextColor(R.id.widget_today_amount, pal.primaryText)
                views.setTextViewText(R.id.widget_today_split, remainingDisplay)
                views.setTextViewText(R.id.widget_period_spend, "Balances Hidden")
                views.setTextColor(R.id.widget_period_spend, pal.secondaryText)
                views.setTextViewText(R.id.widget_remaining, "••••")
                views.setTextColor(R.id.widget_remaining, pal.secondaryText)
                views.setProgressBar(R.id.widget_progress_bar, 100, 0, false)
                views.setTextViewText(R.id.widget_free_after_bills, "••••")
                views.setTextColor(R.id.widget_free_after_bills, pal.primaryText)
                views.setTextViewText(R.id.widget_spent_since_bill, "••••")
                views.setTextColor(R.id.widget_spent_since_bill, pal.primaryText)
                views.setTextViewText(R.id.widget_bill_in, "••")
                views.setTextViewText(R.id.widget_salary_in, "••")
            } else {
                val todayCombined = payload.optLong("todayCombinedSpendPaise", 0L)
                views.setTextViewText(R.id.widget_today_amount, todayDisplay)
                views.setTextColor(
                    R.id.widget_today_amount,
                    if (todayCombined > 0L) pal.coralRed else pal.mintGreen
                )
                val subtitleLine = if (dailyAllowed.isNotEmpty()) {
                    "$todaySplitDisplay · $dailyAllowed"
                } else {
                    todaySplitDisplay
                }
                views.setTextViewText(R.id.widget_today_split, subtitleLine)

                val periodLine = if (limitDisplay == "No Limit") {
                    "$periodSpend Spent"
                } else {
                    "$periodSpend of $limitDisplay"
                }
                views.setTextViewText(R.id.widget_period_spend, periodLine)
                views.setTextColor(R.id.widget_period_spend, pal.coralRed)
                views.setTextViewText(R.id.widget_remaining, remainingDisplay)
                views.setTextColor(
                    R.id.widget_remaining,
                    if (isOverLimit) pal.coralRed else pal.secondaryText
                )
                views.setProgressBar(R.id.widget_progress_bar, 100, progress, false)

                views.setTextViewText(R.id.widget_free_after_bills, freeAfterBills)
                views.setTextColor(
                    R.id.widget_free_after_bills,
                    if (freePositive) pal.mintGreen else pal.coralRed
                )
                views.setTextViewText(R.id.widget_spent_since_bill, spentSinceBill)
                views.setTextColor(R.id.widget_spent_since_bill, pal.coralRed)

                val billFooter = if (billCloseDate.isNotEmpty()) "$billInLabel  $billCloseDate" else billInLabel
                val salaryFooter = if (salaryDate.isNotEmpty()) "$salaryInDays  $salaryDate" else salaryInDays
                views.setTextViewText(R.id.widget_bill_in, billFooter)
                views.setTextViewText(R.id.widget_salary_in, salaryFooter)
            }

            val todayPending = WidgetThemeHelper.deepLinkPendingIntent(
                context,
                appWidgetId * 10 + 1,
                "smsworkbench://today"
            )
            val planPending = WidgetThemeHelper.deepLinkPendingIntent(
                context,
                appWidgetId * 10 + 2,
                "smsworkbench://plan"
            )
            views.setOnClickPendingIntent(R.id.widget_spending_section, todayPending)
            views.setOnClickPendingIntent(R.id.widget_progress_section, planPending)
            views.setOnClickPendingIntent(R.id.widget_footer_section, planPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
