package com.example.wise_spend.notifications

import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.widget.Toast
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONObject

class NotificationActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val notificationId = intent.getIntExtra(EXTRA_NOTIFICATION_ID, -1)
        when (intent.action) {
            ACTION_COPY_OTP -> {
                val otp = intent.getStringExtra(EXTRA_OTP_CODE).orEmpty()
                if (otp.isNotEmpty()) {
                    val clipboard =
                        context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                    clipboard.setPrimaryClip(ClipData.newPlainText("OTP Code", otp))
                    Toast.makeText(
                        context,
                        "Code Copied To Clipboard",
                        Toast.LENGTH_SHORT
                    ).show()
                }
                if (notificationId >= 0) {
                    NotificationManagerCompat.from(context).cancel(notificationId)
                }
            }

            ACTION_DISMISS -> {
                if (notificationId >= 0) {
                    NotificationManagerCompat.from(context).cancel(notificationId)
                }
            }

            ACTION_MARK_NOT_SPEND -> {
                val txnId = intent.getStringExtra(EXTRA_TXN_ID).orEmpty()
                if (txnId.isNotEmpty()) {
                    enqueuePendingAction(
                        context = context,
                        type = "markNotSpend",
                        txnId = txnId,
                    )
                    Toast.makeText(
                        context,
                        "Marked As Not A Spend",
                        Toast.LENGTH_SHORT
                    ).show()
                }
                if (notificationId >= 0) {
                    NotificationManagerCompat.from(context).cancel(notificationId)
                }
            }
        }
    }

    companion object {
        const val ACTION_COPY_OTP = "com.example.wise_spend.ACTION_COPY_OTP"
        const val ACTION_DISMISS = "com.example.wise_spend.ACTION_DISMISS_NOTIF"
        const val ACTION_MARK_NOT_SPEND = "com.example.wise_spend.ACTION_MARK_NOT_SPEND"

        const val EXTRA_NOTIFICATION_ID = "notification_id"
        const val EXTRA_OTP_CODE = "otp_code"
        const val EXTRA_TXN_ID = "txn_id"

        private const val PREFS_NAME = "swb_notif_actions"
        private const val KEY_QUEUE = "pending_actions_json"

        fun enqueuePendingAction(context: Context, type: String, txnId: String) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val existingRaw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
            val arr = try {
                JSONArray(existingRaw)
            } catch (_: Exception) {
                JSONArray()
            }
            arr.put(
                JSONObject().apply {
                    put("type", type)
                    put("txnId", txnId)
                }
            )
            prefs.edit().putString(KEY_QUEUE, arr.toString()).apply()
        }

        fun consumePendingActionsJson(context: Context): String {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
            if (raw != "[]") {
                prefs.edit().remove(KEY_QUEUE).apply()
            }
            return raw
        }
    }
}
