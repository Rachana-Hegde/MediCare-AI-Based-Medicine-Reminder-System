package com.example.medicine_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class NotificationActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        val notificationId = intent.getIntExtra("notification_id", -1)

        Log.d("AlarmAction", "Action received: $action for id=$notificationId")

        // 🔔 Send broadcast to Flutter via intent
        val flutterIntent = Intent("MEDICINE_ALARM_ACTION")
        flutterIntent.putExtra("action", action)
        flutterIntent.putExtra("notification_id", notificationId)

        context.sendBroadcast(flutterIntent)
    }
}
