package dev.localfirst.fitness_local_first

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import org.json.JSONArray
import org.json.JSONObject
import java.time.ZonedDateTime
import java.time.Instant

data class ReminderConfig(val id: String, val enabled: Boolean, val minuteOfDay: Int)

/** Native preferences are a scheduling projection; Flutter's SQLite owns settings. */
class ReminderScheduler(private val context: Context) {
    companion object {
        const val ACTION = "dev.localfirst.fitness.REMINDER"
        const val CHANNEL = "daily_reminders"
        const val KIND = "reminderKind"
        val ids = listOf("food", "water", "workout", "weight")
        fun nextTime(minute: Int, now: ZonedDateTime = ZonedDateTime.now()): Long {
            require(minute in 0..1439)
            var candidate = now.toLocalDate().atTime(minute / 60, minute % 60).atZone(now.zone)
            if (!candidate.isAfter(now)) {
                candidate = now.toLocalDate().plusDays(1).atTime(minute / 60, minute % 60).atZone(now.zone)
            }
            return candidate.toInstant().toEpochMilli()
        }
        fun restoredTime(minute: Int, previous: Long, now: ZonedDateTime = ZonedDateTime.now()): Long {
            require(minute in 0..1439)
            val local = Instant.ofEpochMilli(previous).atZone(now.zone)
            return if (previous >= now.minusHours(1).toInstant().toEpochMilli() &&
                local.hour * 60 + local.minute == minute) previous else nextTime(minute, now)
        }
    }

    private val preferences = context.getSharedPreferences("ritmo_reminders", Context.MODE_PRIVATE)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val notifications = context.getSystemService(NotificationManager::class.java)

    fun allowed(): Boolean {
        ensureChannel()
        return notifications.areNotificationsEnabled() &&
            notifications.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE
    }

    private fun ensureChannel() {
        notifications.createNotificationChannel(NotificationChannel(
            CHANNEL, "Recordatorios diarios", NotificationManager.IMPORTANCE_DEFAULT
        ).apply { description = "Avisos para registrar tus hábitos en Ritmo" })
    }

    fun configuration(): List<ReminderConfig> {
        val data = JSONArray(preferences.getString("configuration", "[]"))
        return (0 until data.length()).map { index ->
            val row = data.getJSONObject(index)
            ReminderConfig(row.getString("id"), row.getBoolean("enabled"), row.getInt("minuteOfDay"))
        }
    }

    fun configure(rows: List<ReminderConfig>) {
        require(rows.size == ids.size && rows.map { it.id }.toSet() == ids.toSet())
        require(rows.all { it.minuteOfDay in 0..1439 })
        val previous = configuration().associateBy { it.id }
        val json = JSONArray()
        rows.forEach { row -> json.put(JSONObject().put("id", row.id).put("enabled", row.enabled).put("minuteOfDay", row.minuteOfDay)) }
        check(preferences.edit().putString("configuration", json.toString()).commit())
        rows.forEach { row ->
            if (!row.enabled) cancel(row.id)
            else schedule(row, preserveNext = previous[row.id] == row)
        }
    }

    fun reschedule() {
        configuration().forEach { if (it.enabled) schedule(it) else cancel(it.id) }
    }

    private fun intent(id: String) = Intent(context, ReminderReceiver::class.java)
        .setAction(ACTION).setData(Uri.parse("ritmo://reminder/$id")).putExtra(KIND, id)

    private fun schedule(row: ReminderConfig, preserveNext: Boolean = false) {
        // Reinstall the alarm after force-stop while preserving an undelivered
        // occurrence, rather than advancing it whenever the app opens.
        val at = if (preserveNext) restoredTime(row.minuteOfDay, preferences.getLong("next_${row.id}", 0)) else nextTime(row.minuteOfDay)
        val pending = PendingIntent.getBroadcast(context, 1000 + ids.indexOf(row.id), intent(row.id)
            .putExtra("minuteOfDay", row.minuteOfDay).putExtra("scheduledAt", at),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        // A daily habit reminder tolerates Android's battery-saving delays.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
        check(preferences.edit().putLong("next_${row.id}", at).commit())
    }

    private fun cancel(id: String) {
        val pending = PendingIntent.getBroadcast(context, 1000 + ids.indexOf(id), intent(id),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
        if (pending != null) { alarms.cancel(pending); pending.cancel() }
        notifications.cancel(1000 + ids.indexOf(id))
        check(preferences.edit().remove("next_$id").commit())
    }

    fun deliver(intent: Intent) {
        val id = intent.getStringExtra(KIND) ?: return
        val row = configuration().firstOrNull { it.id == id && it.enabled } ?: return
        // Reject a stale alarm after editing/disabling a reminder.
        if (intent.getIntExtra("minuteOfDay", -1) != row.minuteOfDay ||
            intent.getLongExtra("scheduledAt", -1) != preferences.getLong("next_$id", 0)) return
        schedule(row)
        if (allowed()) show(id)
    }

    fun sendTest(id: String) {
        require(id in ids)
        check(allowed()) { "Activa las notificaciones de Ritmo en Android." }
        show(id)
    }

    private fun show(id: String) {
        val title = when (id) {
            "food" -> "¿Ya registraste tu comida?"
            "water" -> "Recuerda registrar tu agua"
            "workout" -> "Un momento para entrenar"
            else -> "Registra tu pesaje y medidas"
        }
        val open = PendingIntent.getActivity(context, 2000 + ids.indexOf(id),
            Intent(context, MainActivity::class.java).setAction("dev.localfirst.fitness.OPEN_REMINDER")
                .setData(Uri.parse("ritmo://open/$id")).putExtra(KIND, id)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val notification = Notification.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_reminder).setContentTitle(title)
            .setContentText("Toca para abrir tu registro en Ritmo.")
            .setContentIntent(open).setAutoCancel(true)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setCategory(Notification.CATEGORY_REMINDER).build()
        try { notifications.notify(1000 + ids.indexOf(id), notification) }
        catch (_: SecurityException) { /* Permission may be revoked between checking and posting. */ }
    }
}
