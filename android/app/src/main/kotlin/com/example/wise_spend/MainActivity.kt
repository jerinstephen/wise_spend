package com.example.wise_spend

import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import com.example.wise_spend.sms.LiveSmsBus
import com.example.wise_spend.sms.SmsInboxReader
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.wisespend/flavor")
            .setMethodCallHandler { call, result ->
                if (call.method == "getFlavor") {
                    result.success(BuildConfig.APP_FLAVOR)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.wisespend/sms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkSmsPermission" -> {
                        result.success(SmsInboxReader.hasSmsPermission(this))
                    }
                    "requestSmsPermission" -> {
                        if (SmsInboxReader.hasSmsPermission(this)) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        val perms = SmsInboxReader.requiredPermissions()
                        if (perms.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        if (pendingPermissionResult != null) {
                            result.error("PERMISSION_IN_PROGRESS", "Permission request already in progress", null)
                            return@setMethodCallHandler
                        }
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(this, perms, SMS_PERMISSION_REQUEST_CODE)
                    }
                    "queryInbox" -> {
                        if (!SmsInboxReader.hasSmsPermission(this)) {
                            result.error("PERMISSION_DENIED", "SMS permission not granted", null)
                            return@setMethodCallHandler
                        }
                        val sinceMillis = (call.argument<Number>("sinceMillis") ?: 0L).toLong()
                        val limit = call.argument<Int>("limit") ?: 5000
                        Thread {
                            try {
                                val json = SmsInboxReader.queryInboxJson(this, sinceMillis, limit)
                                runOnUiThread { result.success(json) }
                            } catch (e: SecurityException) {
                                runOnUiThread {
                                    result.error("PERMISSION_DENIED", "SMS permission not granted", null)
                                }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("SMS_QUERY_ERROR", "Unable to query SMS inbox", null)
                                }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "com.wisespend/sms_events")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    LiveSmsBus.attach(events)
                }

                override fun onCancel(arguments: Any?) {
                    LiveSmsBus.attach(null)
                }
            })
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SMS_PERMISSION_REQUEST_CODE) {
            val callback = pendingPermissionResult
            pendingPermissionResult = null
            if (callback != null) {
                val readIdx = permissions.indexOf(android.Manifest.permission.READ_SMS)
                val granted = if (readIdx >= 0 && readIdx < grantResults.size) {
                    grantResults[readIdx] == PackageManager.PERMISSION_GRANTED
                } else {
                    SmsInboxReader.hasSmsPermission(this)
                }
                callback.success(granted)
            }
        }
    }

    companion object {
        private const val SMS_PERMISSION_REQUEST_CODE = 4102
    }
}
