package dev.localfirst.ritmo.wear.service

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import androidx.health.services.client.ExerciseUpdateCallback
import androidx.health.services.client.HealthServices
import androidx.health.services.client.data.Availability
import androidx.health.services.client.data.DataType
import androidx.health.services.client.data.ExerciseConfig
import androidx.health.services.client.data.ExerciseLapSummary
import androidx.health.services.client.data.ExerciseType
import androidx.health.services.client.data.ExerciseUpdate
import androidx.wear.ongoing.OngoingActivity
import androidx.wear.ongoing.Status
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.guava.await
import kotlinx.coroutines.launch
import dev.localfirst.ritmo.wear.MainActivity
import dev.localfirst.ritmo.wear.R
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.ui.components.HEART_RATE

/** Keeps the session alive with the screen off, and reads the heart rate and the distance. */
class TrainingService : Service() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val exercise by lazy { HealthServices.getClient(this).exerciseClient }
    private val callback =
        object : ExerciseUpdateCallback {
            override fun onExerciseUpdateReceived(update: ExerciseUpdate) {
                val now = System.currentTimeMillis()
                val bpm =
                    update.latestMetrics
                        .getData(DataType.HEART_RATE_BPM)
                        .lastOrNull()
                        ?.value
                        ?.toInt()
                if (bpm != null && bpm > 0) {
                    Gym.bpm = bpm
                    Gym.change { it.beat(bpm, now) }
                }
                val meters = update.latestMetrics.getData(DataType.DISTANCE_TOTAL)?.total ?: return
                Gym.change { if (it.run) it.distance(meters) else it }
            }

            override fun onLapSummaryReceived(lapSummary: ExerciseLapSummary) = Unit

            override fun onRegistered() = Unit

            override fun onRegistrationFailed(throwable: Throwable) = Unit

            override fun onAvailabilityChanged(
                dataType: DataType<*, *>,
                availability: Availability,
            ) = Unit
        }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Gym.open(this)
        val a =
            Gym.active
                ?: run {
                    stopSelf()
                    return START_NOT_STICKY
                }
        val location = a.run && has(Manifest.permission.ACCESS_FINE_LOCATION)
        // Without the sensor permission it still counts sets and time; it just cannot be a health
        // service.
        val kind =
            (if (sensors()) ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH else 0) or
                (if (location) ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION else 0)
        if (kind == 0) {
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            ServiceCompat.startForeground(this, 1, notification(a), kind)
        } catch (_: Exception) {
            stopSelf()
            return START_NOT_STICKY
        }
        scope.launch { runCatching { measure(a, location) } }
        return START_STICKY
    }

    private suspend fun measure(a: Active, location: Boolean) {
        val type = if (a.run) ExerciseType.RUNNING else ExerciseType.STRENGTH_TRAINING
        val can =
            exercise.getCapabilitiesAsync().await().typeToCapabilities[type]?.supportedDataTypes
                ?: return
        val wanted =
            buildSet<DataType<*, *>> {
                    if (sensors()) add(DataType.HEART_RATE_BPM)
                    if (a.run && has(Manifest.permission.ACTIVITY_RECOGNITION))
                        add(DataType.DISTANCE_TOTAL)
                }
                .filter { it in can }
                .toSet()
        if (wanted.isEmpty()) return
        exercise.setUpdateCallback(callback)
        exercise
            .startExerciseAsync(
                ExerciseConfig.builder(type)
                    .setDataTypes(wanted)
                    .setIsAutoPauseAndResumeEnabled(false)
                    .setIsGpsEnabled(location)
                    .build()
            )
            .await()
    }

    private fun has(p: String) =
        ContextCompat.checkSelfPermission(this, p) == PackageManager.PERMISSION_GRANTED

    private fun sensors() = has(HEART_RATE)

    private fun notification(a: Active): Notification {
        getSystemService(NotificationManager::class.java)
            .createNotificationChannel(
                NotificationChannel(
                    "training",
                    getString(R.string.channel),
                    NotificationManager.IMPORTANCE_LOW,
                )
            )
        val open =
            PendingIntent.getActivity(
                this,
                0,
                Intent(this, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE,
            )
        val builder =
            NotificationCompat.Builder(this, "training")
                .setSmallIcon(R.drawable.ic_launcher_foreground)
                .setContentTitle(a.name)
                .setContentIntent(open)
                .setOngoing(true)
                .setCategory(NotificationCompat.CATEGORY_WORKOUT)
        // The small mark on the watch face that brings one back to the session.
        OngoingActivity.Builder(this, 1, builder)
            .setStaticIcon(R.drawable.ic_launcher_foreground)
            .setTouchIntent(open)
            .setStatus(Status.Builder().addTemplate(a.name).build())
            .build()
            .apply(this)
        return builder.build()
    }

    override fun onDestroy() {
        runCatching { exercise.endExerciseAsync() }
        scope.cancel()
        super.onDestroy()
    }

    companion object {
        fun start(context: Context) {
            runCatching {
                ContextCompat.startForegroundService(
                    context,
                    Intent(context, TrainingService::class.java),
                )
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, TrainingService::class.java))
        }
    }
}
