package com.example.weather_app

import android.content.Context
import android.widget.Toast
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.BinaryMessenger

class ToastShow {
    companion object {
        fun register(messenger: BinaryMessenger, context: Context) {
            MethodChannel(messenger, "com_weather_toastCalling").setMethodCallHandler { call, result ->
                when (call.method) {
                    "show_toast" -> {
                        val text = call.argument<String>("text")
                        if (text != null) {
                            showingToast(text, context)
                            result.success("Shown")
                        }
                    }

                    else -> result.notImplemented()
                }
            }
        }

        private fun showingToast(text: String, con: Context) {
            Toast.makeText(con, text, Toast.LENGTH_LONG).show()
        }
    }
}