package com.example.wise_spend.notifications

import android.Manifest
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.ForegroundColorSpan
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.example.wise_spend.MainActivity
import com.example.wise_spend.R

object BillNotificationManager {
    private data class ChannelSpec(
        val id: String,
        val name: String,
        val description: String,
        val importance: Int,
        val glyph: String,
        val badgeBgHex: String,
        val badgeTextHex: String,
    )

    private val channels = mapOf(
        "spend" to ChannelSpec(
            id = "swb_spend_alerts",
            name = "Spend Alerts",
            description = "Instant debit alerts with daily pace and card bill status.",
            importance = NotificationManager.IMPORTANCE_HIGH,
            glyph = "₹",
            badgeBgHex = "#F28B82",
            badgeTextHex = "#2D0B0A",
        ),
        "otp" to ChannelSpec(
            id = "swb_otp_codes",
            name = "One-Time Codes",
            description = "Ephemeral bank verification codes with quick copy and 10-minute auto-dismiss.",
            importance = NotificationManager.IMPORTANCE_HIGH,
            glyph = "#",
            badgeBgHex = "#F3C873",
            badgeTextHex = "#2C1D04",
        ),
        "limit" to ChannelSpec(
            id = "swb_limits",
            name = "Limits",
            description = "Monthly cap thresholds and budget pacing updates.",
            importance = NotificationManager.IMPORTANCE_DEFAULT,
            glyph = "!",
            badgeBgHex = "#E59F68",
            badgeTextHex = "#2D1605",
        ),
        "bills" to ChannelSpec(
            id = "swb_bill_reminders",
            name = "Bills",
            description = "Upcoming EMIs, bills, card statement generation, and AutoPay reminders.",
            importance = NotificationManager.IMPORTANCE_DEFAULT,
            glyph = "□",
            badgeBgHex = "#E88B84",
            badgeTextHex = "#2E0C0A",
        ),
        "income" to ChannelSpec(
            id = "swb_income",
            name = "Income",
            description = "Salary and incoming credits with updated free cash after bills.",
            importance = NotificationManager.IMPORTANCE_DEFAULT,
            glyph = "+",
            badgeBgHex = "#81C995",
            badgeTextHex = "#082914",
        ),
        "summary" to ChannelSpec(
            id = "swb_daily_summary",
            name = "Daily Summary",
            description = "Evening daily spend recap and tomorrow's allowance.",
            importance = NotificationManager.IMPORTANCE_LOW,
            glyph = "Σ",
            badgeBgHex = "#9CE2CD",
            badgeTextHex = "#082921",
        ),
    )

    fun hasNotificationPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return true
        }
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun requestPermission(activity: Activity, requestCode: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ActivityCompat.requestPermissions(
                activity,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                requestCode
            )
        }
    }

    fun ensureAllChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        for (spec in channels.values) {
            if (manager.getNotificationChannel(spec.id) == null) {
                val channel = NotificationChannel(spec.id, spec.name, spec.importance).apply {
                    description = spec.description
                }
                manager.createNotificationChannel(channel)
            }
        }
    }

    fun showBillReminder(
        context: Context,
        notificationId: Int,
        title: String,
        body: String,
        route: String
    ): Boolean {
        return showRichAlert(
            context = context,
            notificationId = notificationId,
            channelKey = "bills",
            timeLabel = "now",
            titleMarkup = title,
            line1Markup = body,
            line2Markup = null,
            route = route,
            actions = listOf(
                mapOf("label" to "Plan Payment", "type" to "route", "value" to route, "style" to "default")
            ),
            timeoutMs = null,
        )
    }

    fun showRichAlert(
        context: Context,
        notificationId: Int,
        channelKey: String,
        timeLabel: String,
        titleMarkup: String,
        line1Markup: String,
        line2Markup: String?,
        route: String,
        actions: List<Map<String, Any?>>,
        timeoutMs: Long?,
    ): Boolean {
        if (!hasNotificationPermission(context)) {
            return false
        }
        ensureAllChannels(context)
        val spec = channels[channelKey] ?: channels.getValue("bills")

        val isDark = (context.resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

        val coralHex = if (isDark) "#F28B82" else "#C5221F"
        val mintHex = if (isDark) "#81C995" else "#137333"
        val primaryText = Color.parseColor(if (isDark) "#F4EFF6" else "#1C1B1F")
        val bodyText = Color.parseColor(if (isDark) "#C4C7C5" else "#49454F")
        val headerText = Color.parseColor(if (isDark) "#A29BA9" else "#5D5866")

        val badgeBitmap = renderBadgeBitmap(
            sizePx = (context.resources.displayMetrics.density * 24).toInt().coerceAtLeast(48),
            bgColor = Color.parseColor(spec.badgeBgHex),
            textColor = Color.parseColor(spec.badgeTextHex),
            glyph = spec.glyph,
        )

        val titleSpan = parseRichText(titleMarkup, coralHex, mintHex)
        val line1Span = parseRichText(line1Markup, coralHex, mintHex)
        val line2Span = line2Markup?.takeIf { it.isNotBlank() }?.let {
            parseRichText(it, coralHex, mintHex)
        }
        val headerLine = if (timeLabel.isNotBlank()) {
            "SMS Workbench · ${spec.name} · $timeLabel"
        } else {
            "SMS Workbench · ${spec.name}"
        }

        val collapsed = RemoteViews(context.packageName, R.layout.sms_rich_notification_collapsed).apply {
            setInt(
                R.id.notif_root,
                "setBackgroundResource",
                if (isDark) R.drawable.notif_card_bg_dark else R.drawable.notif_card_bg_light,
            )
            setImageViewBitmap(R.id.notif_badge, badgeBitmap)
            setTextViewText(R.id.notif_header, headerLine)
            setTextColor(R.id.notif_header, headerText)
            setTextViewText(R.id.notif_title, titleSpan)
            setTextColor(R.id.notif_title, primaryText)
            setTextViewText(R.id.notif_line1, line1Span)
            setTextColor(R.id.notif_line1, bodyText)
        }

        val expanded = RemoteViews(context.packageName, R.layout.sms_rich_notification_expanded).apply {
            setInt(
                R.id.notif_root,
                "setBackgroundResource",
                if (isDark) R.drawable.notif_card_bg_dark else R.drawable.notif_card_bg_light,
            )
            setImageViewBitmap(R.id.notif_badge, badgeBitmap)
            setTextViewText(R.id.notif_header, headerLine)
            setTextColor(R.id.notif_header, headerText)
            setTextViewText(R.id.notif_title, titleSpan)
            setTextColor(R.id.notif_title, primaryText)
            setTextViewText(R.id.notif_line1, line1Span)
            setTextColor(R.id.notif_line1, bodyText)

            if (line2Span != null) {
                setViewVisibility(R.id.notif_line2, View.VISIBLE)
                setTextViewText(R.id.notif_line2, line2Span)
                setTextColor(R.id.notif_line2, bodyText)
            } else {
                setViewVisibility(R.id.notif_line2, View.GONE)
            }

            if (actions.isNotEmpty()) {
                setViewVisibility(R.id.notif_actions_row, View.VISIBLE)
                bindActionButton(
                    context = context,
                    views = this,
                    btnId = R.id.notif_btn1,
                    notificationId = notificationId,
                    reqCode = notificationId * 10 + 1,
                    action = actions[0],
                    isDark = isDark,
                )
                if (actions.size > 1) {
                    bindActionButton(
                        context = context,
                        views = this,
                        btnId = R.id.notif_btn2,
                        notificationId = notificationId,
                        reqCode = notificationId * 10 + 2,
                        action = actions[1],
                        isDark = isDark,
                    )
                } else {
                    setViewVisibility(R.id.notif_btn2, View.GONE)
                }
            } else {
                setViewVisibility(R.id.notif_actions_row, View.GONE)
            }
        }

        val contentIntent = PendingIntent.getActivity(
            context,
            notificationId * 10,
            Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse(route)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val plainTitle = stripRichTags(titleMarkup)
        val plainBody = buildString {
            append(stripRichTags(line1Markup))
            if (!line2Markup.isNullOrBlank()) {
                append('\n')
                append(stripRichTags(line2Markup))
            }
        }

        val builder = NotificationCompat.Builder(context, spec.id)
            .setSmallIcon(R.drawable.ic_notif_workbench)
            .setColor(Color.parseColor(spec.badgeBgHex))
            .setContentTitle(plainTitle)
            .setContentText(stripRichTags(line1Markup))
            .setStyle(NotificationCompat.BigTextStyle().bigText(plainBody))
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setPriority(
                if (spec.importance >= NotificationManager.IMPORTANCE_HIGH) {
                    NotificationCompat.PRIORITY_HIGH
                } else {
                    NotificationCompat.PRIORITY_DEFAULT
                }
            )
            .setAutoCancel(true)
            .setContentIntent(contentIntent)

        if (timeoutMs != null && timeoutMs > 0L) {
            builder.setTimeoutAfter(timeoutMs)
        }

        NotificationManagerCompat.from(context).notify(notificationId, builder.build())
        return true
    }

    private fun bindActionButton(
        context: Context,
        views: RemoteViews,
        btnId: Int,
        notificationId: Int,
        reqCode: Int,
        action: Map<String, Any?>,
        isDark: Boolean,
    ) {
        val label = action["label"]?.toString().orEmpty()
        val type = action["type"]?.toString().orEmpty()
        val value = action["value"]?.toString().orEmpty()
        val style = action["style"]?.toString() ?: "default"
        if (label.isEmpty()) {
            views.setViewVisibility(btnId, View.GONE)
            return
        }

        views.setViewVisibility(btnId, View.VISIBLE)
        views.setTextViewText(btnId, label)

        if (style == "mint") {
            views.setInt(btnId, "setBackgroundResource", R.drawable.notif_pill_mint)
            views.setTextColor(btnId, Color.parseColor("#0A2A15"))
        } else {
            views.setInt(
                btnId,
                "setBackgroundResource",
                if (isDark) R.drawable.notif_pill_dark else R.drawable.notif_pill_light,
            )
            views.setTextColor(btnId, Color.parseColor(if (isDark) "#E8EAED" else "#1C1B1F"))
        }

        val pendingIntent = when (type) {
            "copyOtp" -> PendingIntent.getBroadcast(
                context,
                reqCode,
                Intent(context, NotificationActionReceiver::class.java).apply {
                    this.action = NotificationActionReceiver.ACTION_COPY_OTP
                    putExtra(NotificationActionReceiver.EXTRA_NOTIFICATION_ID, notificationId)
                    putExtra(NotificationActionReceiver.EXTRA_OTP_CODE, value)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            "dismiss" -> PendingIntent.getBroadcast(
                context,
                reqCode,
                Intent(context, NotificationActionReceiver::class.java).apply {
                    this.action = NotificationActionReceiver.ACTION_DISMISS
                    putExtra(NotificationActionReceiver.EXTRA_NOTIFICATION_ID, notificationId)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            "markNotSpend" -> PendingIntent.getBroadcast(
                context,
                reqCode,
                Intent(context, NotificationActionReceiver::class.java).apply {
                    this.action = NotificationActionReceiver.ACTION_MARK_NOT_SPEND
                    putExtra(NotificationActionReceiver.EXTRA_NOTIFICATION_ID, notificationId)
                    putExtra(NotificationActionReceiver.EXTRA_TXN_ID, value)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            else -> PendingIntent.getActivity(
                context,
                reqCode,
                Intent(context, MainActivity::class.java).apply {
                    this.action = Intent.ACTION_VIEW
                    data = Uri.parse(value.ifEmpty { "smsworkbench://today" })
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        views.setOnClickPendingIntent(btnId, pendingIntent)
    }

    private fun renderBadgeBitmap(
        sizePx: Int,
        bgColor: Int,
        textColor: Int,
        glyph: String,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = bgColor
            style = Paint.Style.FILL
        }
        val radius = sizePx / 2f
        canvas.drawCircle(radius, radius, radius, bgPaint)

        val fgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textColor
            textSize = sizePx * 0.56f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            textAlign = Paint.Align.CENTER
        }
        val yOffset = (canvas.height / 2f) - ((fgPaint.descent() + fgPaint.ascent()) / 2f)
        canvas.drawText(glyph, radius, yOffset, fgPaint)
        return bitmap
    }

    private fun parseRichText(
        markup: String,
        coralHex: String,
        mintHex: String,
    ): CharSequence {
        val ssb = SpannableStringBuilder()
        var idx = 0
        val regex = Regex("<(red|mint)>(.*?)</\\1>")
        for (match in regex.findAll(markup)) {
            if (match.range.first > idx) {
                ssb.append(markup.substring(idx, match.range.first))
            }
            val start = ssb.length
            val inner = match.groupValues[2]
            ssb.append(inner)
            val end = ssb.length
            val color = Color.parseColor(if (match.groupValues[1] == "mint") mintHex else coralHex)
            ssb.setSpan(ForegroundColorSpan(color), start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            idx = match.range.last + 1
        }
        if (idx < markup.length) {
            ssb.append(markup.substring(idx))
        }
        return ssb
    }

    private fun stripRichTags(markup: String): String {
        return markup
            .replace("<red>", "")
            .replace("</red>", "")
            .replace("<mint>", "")
            .replace("</mint>", "")
    }

    private const val PREF_FILE = "swb_notif_prefs"
    private const val KEY_OTP_ENABLED = "otp_enabled"

    fun setOtpEnabled(context: Context, enabled: Boolean) {
        context.getSharedPreferences(PREF_FILE, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_OTP_ENABLED, enabled)
            .apply()
    }

    fun isOtpEnabled(context: Context): Boolean {
        return context.getSharedPreferences(PREF_FILE, Context.MODE_PRIVATE)
            .getBoolean(KEY_OTP_ENABLED, true)
    }

    fun showOtpFromSmsIfMatched(
        context: Context,
        address: String,
        body: String,
        timestampMs: Long,
    ): Boolean {
        if (!isOtpEnabled(context) || !hasNotificationPermission(context)) {
            return false
        }
        val otpContext = Regex(
            "\\b(?:otp|one\\s*time\\s*password|verification\\s*code|passcode)\\b",
            RegexOption.IGNORE_CASE,
        )
        if (!otpContext.containsMatchIn(body)) return false
        val codeMatch = Regex("\\b([0-9]{4,8})\\b").find(body) ?: return false
        val code = codeMatch.groupValues[1]
        val upper = "${address.uppercase()} ${body.uppercase()}"
        val bankName = when {
            upper.contains("HDFC") -> "HDFC"
            upper.contains("ICICI") -> "ICICI"
            upper.contains("SBI") -> "SBI"
            upper.contains("KOTAK") -> "Kotak"
            upper.contains("AXIS") -> "Axis"
            else -> "Bank"
        }
        return showRichAlert(
            context = context,
            notificationId = ((timestampMs / 1000L).toInt().and(0x7FFF)) + 4000,
            channelKey = "otp",
            timeLabel = "now",
            titleMarkup = "$bankName Bank Code Received",
            line1Markup = "Tap Copy To Use It. Never Share It With Anyone.",
            line2Markup = "Disappears In 10 Min.",
            route = "smsworkbench://alerts",
            actions = listOf(
                mapOf("label" to "Copy Code", "type" to "copyOtp", "value" to code, "style" to "mint"),
                mapOf("label" to "Dismiss", "type" to "dismiss", "value" to "dismiss", "style" to "default"),
            ),
            timeoutMs = 10 * 60 * 1000L,
        )
    }
}
