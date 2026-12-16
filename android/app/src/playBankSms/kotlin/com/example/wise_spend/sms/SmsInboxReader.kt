package com.example.wise_spend.sms

import android.content.Context
import android.provider.Telephony
import org.json.JSONArray
import org.json.JSONObject

object SmsInboxReader {
    private val financeRegex = Regex(
        "(rs\\.?|inr|₹|debited|credited|upi|card|a/c|acct|avl bal)",
        RegexOption.IGNORE_CASE
    )

    fun queryInboxJson(context: Context, limit: Int): String {
        val array = JSONArray()
        val cursor = context.contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(
                Telephony.Sms.ADDRESS,
                Telephony.Sms.BODY,
                Telephony.Sms.DATE
            ),
            null,
            null,
            "${Telephony.Sms.DATE} DESC"
        )
        cursor?.use { c ->
            val addrIdx = c.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIdx = c.getColumnIndex(Telephony.Sms.BODY)
            val dateIdx = c.getColumnIndex(Telephony.Sms.DATE)
            var count = 0
            while (c.moveToNext() && count < limit) {
                val body = if (bodyIdx >= 0) c.getString(bodyIdx) ?: "" else ""
                if (!financeRegex.containsMatchIn(body)) continue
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
