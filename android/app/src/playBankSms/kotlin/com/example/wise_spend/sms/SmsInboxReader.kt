package com.example.wise_spend.sms

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Telephony
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject

object SmsInboxReader {
    private val financeRegex = Regex(
        "(rs\\.?|inr|₹|debited|credited|upi|card|a/c|acct|avl bal|available|outstanding|statement|total due|amount due|hdfc|kotak|sbi|icici|axis)",
        RegexOption.IGNORE_CASE
    )

    fun requiredPermissions(): Array<String> {
        val perms = mutableListOf(
            Manifest.permission.READ_SMS,
            Manifest.permission.RECEIVE_SMS
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            perms.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        return perms.toTypedArray()
    }

    fun hasSmsPermission(context: Context): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.READ_SMS
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun isFinanceMessage(body: String): Boolean = financeRegex.containsMatchIn(body)

    fun queryInboxJson(context: Context, sinceMillis: Long, limit: Int): String {
        val array = JSONArray()
        val selection = if (sinceMillis > 0L) "${Telephony.Sms.DATE} > ?" else null
        val selectionArgs = if (sinceMillis > 0L) arrayOf(sinceMillis.toString()) else null
        val cursor = context.contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(
                Telephony.Sms.ADDRESS,
                Telephony.Sms.BODY,
                Telephony.Sms.DATE
            ),
            selection,
            selectionArgs,
            "${Telephony.Sms.DATE} DESC"
        )
        cursor?.use { c ->
            val addrIdx = c.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIdx = c.getColumnIndex(Telephony.Sms.BODY)
            val dateIdx = c.getColumnIndex(Telephony.Sms.DATE)
            var count = 0
            while (c.moveToNext() && count < limit) {
                val body = if (bodyIdx >= 0) c.getString(bodyIdx) ?: "" else ""
                if (!isFinanceMessage(body)) continue
                val obj = JSONObject()
                obj.put("address", if (addrIdx >= 0) c.getString(addrIdx) ?: "" else "")
                obj.put("body", body)
                obj.put("date", if (dateIdx >= 0) c.getLong(dateIdx) else 0L)
                array.put(obj)
                count++
            }
        }
        return array.toString()
    }
}
