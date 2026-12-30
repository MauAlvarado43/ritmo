package dev.localfirst.fitness_local_first

import android.content.Intent
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDate
import java.time.Period
import java.time.ZoneId
import java.time.temporal.ChronoUnit
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** Reads sleep, steps and weight from Health Connect, where Samsung Health and other apps leave them. It never writes. */
class HealthLink(private val activity: FlutterFragmentActivity, messenger: BinaryMessenger) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val channel = MethodChannel(messenger, "magnesia/health")
    private var asking: MethodChannel.Result? = null
    private val permissions = mapOf(
        "sleep" to HealthPermission.getReadPermission(SleepSessionRecord::class),
        "steps" to HealthPermission.getReadPermission(StepsRecord::class),
        "weight" to HealthPermission.getReadPermission(WeightRecord::class),
    )
    private val launcher = activity.registerForActivityResult(PermissionController.createRequestPermissionResultContract()) { given ->
        asking?.success(permissions.filterValues { it in given }.keys.toList())
        asking = null
    }
    private val available get() = HealthConnectClient.getSdkStatus(activity) == HealthConnectClient.SDK_AVAILABLE
    private val client get() = HealthConnectClient.getOrCreate(activity)

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "ask") {
                asking?.success(emptyList<String>())
                asking = result
                launcher.launch(permissions.values.toSet())
                return@setMethodCallHandler
            }
            scope.launch {
                try {
                    result.success(handle(call))
                } catch (e: Exception) {
                    result.error("HEALTH", e.message, null)
                }
            }
        }
    }

    private suspend fun granted(): List<String> =
        client.permissionController.getGrantedPermissions().let { given -> permissions.filterValues { it in given }.keys.toList() }

    private suspend fun handle(call: MethodCall): Any? = when (call.method) {
        "status" -> mapOf("available" to available, "granted" to if (available) granted() else emptyList())
        "open" -> activity.startActivity(Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS)).let { null }
        "read" -> read((call.arguments as Number).toLong())
        else -> null
    }

    private suspend fun read(days: Long): Map<String, Any> {
        val given = granted()
        val zone = ZoneId.systemDefault()
        val from = LocalDate.now().minusDays(days)
        val range = TimeRangeFilter.between(from.atStartOfDay(zone).toInstant(), Instant.now())
        val out = mutableMapOf<String, Any>()
        if ("sleep" in given) out["sleep"] = client.readRecords(ReadRecordsRequest(SleepSessionRecord::class, range)).records.map { night ->
            mapOf(
                "id" to night.metadata.id, "start" to night.startTime.toEpochMilli(), "end" to night.endTime.toEpochMilli(),
                "stages" to night.stages.sortedBy { it.startTime }.mapNotNull { s ->
                    val minutes = ChronoUnit.MINUTES.between(s.startTime, s.endTime).toInt()
                    stage(s.stage)?.takeIf { minutes > 0 }?.let { listOf(it, minutes) }
                },
            )
        }
        if ("steps" in given) out["steps"] = client.aggregateGroupByPeriod(
            AggregateGroupByPeriodRequest(setOf(StepsRecord.COUNT_TOTAL), TimeRangeFilter.between(from.atStartOfDay(), LocalDate.now().plusDays(1).atStartOfDay()), Period.ofDays(1)),
        ).mapNotNull { day -> day.result[StepsRecord.COUNT_TOTAL]?.let { mapOf("day" to day.startTime.toLocalDate().toString(), "steps" to it) } }
        if ("weight" in given) out["weight"] = client.readRecords(ReadRecordsRequest(WeightRecord::class, range)).records
            .associateBy { it.time.atZone(zone).toLocalDate() }.map { (day, w) -> mapOf("day" to day.toString(), "kg" to w.weight.inKilograms) }
        return out
    }

    private fun stage(kind: Int): String? = when (kind) {
        SleepSessionRecord.STAGE_TYPE_AWAKE, SleepSessionRecord.STAGE_TYPE_AWAKE_IN_BED, SleepSessionRecord.STAGE_TYPE_OUT_OF_BED -> "awake"
        SleepSessionRecord.STAGE_TYPE_REM -> "rem"
        SleepSessionRecord.STAGE_TYPE_DEEP -> "deep"
        SleepSessionRecord.STAGE_TYPE_LIGHT, SleepSessionRecord.STAGE_TYPE_SLEEPING -> "light"
        else -> null
    }

    fun close() {
        channel.setMethodCallHandler(null)
        asking = null
        scope.cancel()
    }
}
