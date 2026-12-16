package com.example.wise_spend.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import com.example.wise_spend.R

class MoneyWidgetConfigActivity : Activity() {

    private var appWidgetId: Int = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)

        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        // Validate widget placement ownership before loading or saving settings.
        val appWidgetManager = AppWidgetManager.getInstance(this)
        val info = appWidgetManager.getAppWidgetInfo(appWidgetId)
        if (info == null || info.provider.packageName != packageName) {
            finish()
            return
        }

        setContentView(R.layout.money_widget_config_activity)

        val limitInput = findViewById<EditText>(R.id.config_monthly_limit)
        val dayInput = findViewById<EditText>(R.id.config_statement_day)
        val thresholdInput = findViewById<EditText>(R.id.config_low_balance_threshold)
        val cardInput = findViewById<EditText>(R.id.config_card_id)
        val saveButton = findViewById<Button>(R.id.config_save_button)

        saveButton.setOnClickListener {
            // Re-validate widget ownership on save.
            val currentInfo = appWidgetManager.getAppWidgetInfo(appWidgetId)
            if (currentInfo == null || currentInfo.provider.packageName != packageName) {
                Toast.makeText(this, "Invalid Widget Placement", Toast.LENGTH_SHORT).show()
                finish()
                return@setOnClickListener
            }

            val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            prefs.edit()
                .putString("config_limit_$appWidgetId", limitInput.text.toString().trim())
                .putString("config_day_$appWidgetId", dayInput.text.toString().trim())
                .putString("config_low_bal_$appWidgetId", thresholdInput.text.toString().trim())
                .putString("config_card_$appWidgetId", cardInput.text.toString().trim())
                .apply()

            MoneyWidgetProvider.updateWidget(this, appWidgetManager, appWidgetId)

            val resultValue = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            setResult(RESULT_OK, resultValue)
            finish()
        }
    }
}
