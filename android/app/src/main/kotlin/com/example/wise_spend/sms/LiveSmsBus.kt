package com.example.wise_spend.sms

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import org.json.JSONObject

object LiveSmsBus {
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile
    private var sink: EventChannel.EventSink? = null

    fun attach(eventSink: EventChannel.EventSink?) {
        sink = eventSink
    }

    fun emit(address: String, body: String, timestampMs: Long) {
        val activeSink = sink ?: return
        val json = JSONObject().apply {
            put("address", address)
            put("body", body)
            put("date", timestampMs)
        }.toString()
        mainHandler.post {
            activeSink.success(json)
        }
    }
}
