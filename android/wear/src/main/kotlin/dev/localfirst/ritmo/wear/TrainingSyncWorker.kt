package dev.localfirst.ritmo.wear

import android.content.Context
import androidx.work.*
import java.util.concurrent.TimeUnit

/** Durable retry even when the UI and sensor service have stopped. */
class TrainingSyncWorker(context: Context, parameters: WorkerParameters) : CoroutineWorker(context, parameters) {
    override suspend fun doWork(): Result = try {
        TrainingStore.flush(applicationContext)
        PulseStore.flush(applicationContext)
        Result.success()
    } catch (_: Exception) { Result.retry() }
    companion object {
        fun enqueue(context: Context) {
            WorkManager.getInstance(context).enqueueUniqueWork("training-sync", ExistingWorkPolicy.APPEND_OR_REPLACE,
                OneTimeWorkRequestBuilder<TrainingSyncWorker>().build())
            WorkManager.getInstance(context).enqueueUniquePeriodicWork("training-recovery", ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequestBuilder<TrainingSyncWorker>(15, TimeUnit.MINUTES).build())
        }
    }
}
