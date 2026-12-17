package com.example.wise_spend.sms

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import com.example.wise_spend.notifications.BillNotificationManager
import com.example.wise_spend.widget.MoneyWidgetProvider

class SmsBroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        for (msg in messages) {
            val address = msg.originatingAddress ?: ""
            val body = msg.messageBody ?: ""
            val ts = msg.timestampMillis
            if (body.isNotEmpty() && SmsInboxReader.isFinanceMessage(body)) {
                BillNotificationManager.showOtpFromSmsIfMatched(context, address, body, ts)
                LiveSmsBus.emit(address, body, ts)
            }
        }
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, MoneyWidgetProvider::class.java)
        )
        if (ids.isNotEmpty()) {
            MoneyWidgetProvider().onUpdate(context, manager, ids)
        }
    }
}
