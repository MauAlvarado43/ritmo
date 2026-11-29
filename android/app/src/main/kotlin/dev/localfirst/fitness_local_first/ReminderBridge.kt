package dev.localfirst.fitness_local_first

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class ReminderBridge(private val activity: MainActivity, messenger: BinaryMessenger) {
    private val scheduler = ReminderScheduler(activity)
    private val channel = MethodChannel(messenger, "dev.localfirst.fitness/reminders")
    private var permissionResult: MethodChannel.Result? = null
    private val permission = activity.registerForActivityResult(ActivityResultContracts.RequestPermission()) {
        permissionResult?.success(scheduler.allowed())
        permissionResult = null
    }

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "status" -> result.success(scheduler.allowed())
                    "requestPermission" -> {
                        if (permissionResult != null) result.error("BUSY", "La solicitud de permiso está abierta.", null)
                        else if (Build.VERSION.SDK_INT >= 33 && activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            permissionResult = result
                            permission.launch(Manifest.permission.POST_NOTIFICATIONS)
                        } else result.success(scheduler.allowed())
                    }
                    "configure" -> {
                        val rows = (call.arguments as List<*>).map {
                            val row = it as Map<*, *>
                            ReminderConfig(row["id"] as String, row["enabled"] as Boolean, (row["minuteOfDay"] as Number).toInt())
                        }
                        scheduler.configure(rows)
                        result.success(null)
                    }
                    "configuration" -> result.success(scheduler.configuration().map {
                        mapOf("id" to it.id, "enabled" to it.enabled, "minuteOfDay" to it.minuteOfDay)
                    })
                    "openSettings" -> {
                        activity.startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName))
                        result.success(null)
                    }
                    "sendTest" -> { scheduler.sendTest(call.arguments as String); result.success(null) }
                    "takeLaunch" -> {
                        val id = activity.intent?.getStringExtra(ReminderScheduler.KIND)
                        activity.intent?.removeExtra(ReminderScheduler.KIND)
                        result.success(id?.takeIf { it in ReminderScheduler.ids })
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("REMINDER_ERROR", "No se pudo actualizar el recordatorio: ${error.message}", null)
            }
        }
    }

    fun onNewIntent(intent: Intent) {
        val id = intent.getStringExtra(ReminderScheduler.KIND) ?: return
        if (id !in ReminderScheduler.ids) return
        channel.invokeMethod("openReminder", id, object : MethodChannel.Result {
            override fun success(result: Any?) { activity.intent?.removeExtra(ReminderScheduler.KIND) }
            override fun error(code: String, message: String?, details: Any?) {}
            override fun notImplemented() {}
        })
    }

    fun close() {
        permissionResult?.error("CLOSED", "La pantalla de permisos se cerró.", null)
        permissionResult = null
        permission.unregister()
        channel.setMethodCallHandler(null)
    }
}
