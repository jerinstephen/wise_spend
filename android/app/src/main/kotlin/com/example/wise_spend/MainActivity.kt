package com.example.wise_spend

import com.example.wise_spend.sms.SmsInboxReader
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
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
                if (call.method == "queryInbox") {
                    val limit = call.argument<Int>("limit") ?: 200
                    try {
                        result.success(SmsInboxReader.queryInboxJson(this, limit))
                    } catch (e: SecurityException) {
                        result.error("PERMISSION_DENIED", "SMS permission not granted", null)
                    } catch (e: Exception) {
                        result.error("SMS_QUERY_ERROR", "Unable to query SMS inbox", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
