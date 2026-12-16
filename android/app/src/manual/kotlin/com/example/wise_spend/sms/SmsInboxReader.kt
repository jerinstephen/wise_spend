package com.example.wise_spend.sms

import android.content.Context

object SmsInboxReader {
    fun requiredPermissions(): Array<String> = emptyArray()

    fun hasSmsPermission(context: Context): Boolean = false

    fun queryInboxJson(context: Context, sinceMillis: Long, limit: Int): String = "[]"
}
