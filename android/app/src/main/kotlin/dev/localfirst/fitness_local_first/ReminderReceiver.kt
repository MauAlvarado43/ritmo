package dev.localfirst.fitness_local_first

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            val scheduler = ReminderScheduler(context)
            when (intent.action) {
                ReminderScheduler.ACTION -> scheduler.deliver(intent)
                Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED,
                Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_MY_PACKAGE_REPLACED -> scheduler.reschedule()
            }
        } catch (error: Exception) {
            Log.e("RitmoReminders", "Could not restore the local reminder schedule", error)
        }
    }
}
