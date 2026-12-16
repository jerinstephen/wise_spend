package com.example.wise_spend.sms

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import com.example.wise_spend.widget.MoneyWidgetProvider

class SmsBroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != "android.provider.Telephony.SMS_RECEIVED") return
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, MoneyWidgetProvider::class.java)
        )
        if (ids.isNotEmpty()) {
            MoneyWidgetProvider().onUpdate(context, manager, ids)
        }
    }
}
