package dev.localfirst.fitness_local_first

import android.content.Intent
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.*
import androidx.health.connect.client.records.metadata.DataOrigin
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
import kotlin.math.roundToLong
import kotlin.reflect.KClass
import kotlinx.coroutines.*

/** Foreground, read-only access. Source filtering is enforced on Android and Dart. */
class HealthConnectBridge(private val activity: FlutterFragmentActivity, messenger: BinaryMessenger) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val channel = MethodChannel(messenger, "dev.localfirst.fitness/health-connect")
    private var permissionResult: MethodChannel.Result? = null
    private val types = mapOf(
        "steps" to StepsRecord::class, "weight" to WeightRecord::class,
        "heart" to HeartRateRecord::class, "sleep" to SleepSessionRecord::class,
        "exercise" to ExerciseSessionRecord::class, "nutrition" to NutritionRecord::class,
        "distance" to DistanceRecord::class,
    )
    private val launcher = activity.registerForActivityResult(
        PermissionController.createRequestPermissionResultContract()
    ) {
        val pending = permissionResult
        permissionResult = null
        if (pending != null) execute(pending) { status() }
    }

    init { channel.setMethodCallHandler(::handle) }
    fun close() {
        channel.setMethodCallHandler(null)
        permissionResult?.error("INTERRUPTED", "Solicitud interrumpida. Vuelve a abrir Ritmo.", null)
        permissionResult = null
        scope.cancel()
    }

    private fun client(): HealthConnectClient {
        check(HealthConnectClient.getSdkStatus(activity) == HealthConnectClient.SDK_AVAILABLE) {
            "Health Connect no está disponible. Instálalo o actualízalo desde los ajustes del teléfono."
        }
        return HealthConnectClient.getOrCreate(activity)
    }

    private suspend fun status(): Map<String, Any?> {
        val sdk = HealthConnectClient.getSdkStatus(activity)
        if (sdk != HealthConnectClient.SDK_AVAILABLE) return mapOf(
            "available" to false, "needsUpdate" to (sdk == HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED),
            "grantedKinds" to emptyList<String>(), "historyAvailable" to false, "historyGranted" to false,
        )
        val c = client()
        val permissions = c.permissionController.getGrantedPermissions()
        return mapOf(
            "available" to true, "needsUpdate" to false,
            "grantedKinds" to types.filterValues { HealthPermission.getReadPermission(it) in permissions }.keys.toList(),
            "historyAvailable" to (c.features.getFeatureStatus(HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY)
                == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE),
            "historyGranted" to (HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY in permissions),
        )
    }

    private fun execute(result: MethodChannel.Result, operation: suspend () -> Any?) {
        scope.launch {
            try {
                val value = operation()
                if (value !== WAITING) result.success(value)
            }
            catch (e: CancellationException) { throw e }
            catch (e: SecurityException) {
                if (permissionResult === result) permissionResult = null
                result.error("PERMISSION_DENIED", "Permiso de salud revocado o acceso histórico no autorizado. Revisa Health Connect.", null)
            } catch (e: Exception) {
                if (permissionResult === result) permissionResult = null
                result.error("HEALTH_UNAVAILABLE", e.message ?: "No se pudo leer Health Connect. Reintenta con Ritmo en primer plano.", null)
            }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> execute(result) { status() }
            "requestPermissions" -> execute(result) {
                if (permissionResult != null) error("Ya hay una solicitud de permisos abierta.")
                val requested = call.argument<List<String>>("kinds") ?: emptyList()
                require(requested.isNotEmpty() && requested.all { it in types })
                val c = client()
                val permissions = requested.map { HealthPermission.getReadPermission(types.getValue(it)) }.toMutableSet()
                if (call.argument<Boolean>("history") == true &&
                    c.features.getFeatureStatus(HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE) {
                    permissions.add(HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY)
                }
                // This call completes in the ActivityResult callback, not at launch.
                permissionResult = result
                launcher.launch(permissions)
                WAITING
            }
            "readPage" -> execute(result) { readPage(call) }
            "openSettings" -> {
                try {
                    activity.startActivity(Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS))
                    result.success(null)
                } catch (_: Exception) { result.error("SETTINGS_UNAVAILABLE", "Busca Health Connect en los ajustes de Android.", null) }
            }
            else -> result.notImplemented()
        }
    }

    private suspend fun readPage(call: MethodCall): Map<String, Any?> {
        val kind = requireNotNull(call.argument<String>("kind"))
        require(kind in types)
        val start = Instant.ofEpochMilli(requireNotNull(call.argument<Number>("startMs")).toLong())
        val end = Instant.ofEpochMilli(requireNotNull(call.argument<Number>("endMs")).toLong())
        require(start < end)
        val c = client()
        require(HealthPermission.getReadPermission(types.getValue(kind)) in c.permissionController.getGrantedPermissions()) {
            "No autorizaste la categoría seleccionada."
        }
        if (kind == "steps" || kind == "distance") return dailyTotals(c, call, kind)
        val token = call.argument<String>("pageToken")
        suspend fun <T : Record> read(type: KClass<T>, encode: (T) -> Map<String, Any?>): Map<String, Any?> {
            val page = c.readRecords(ReadRecordsRequest(
                recordType = type, timeRangeFilter = TimeRangeFilter.between(start, end),
                dataOriginFilter = setOf(DataOrigin(SAMSUNG)), pageSize = if (kind == "heart") 32 else 200,
                pageToken = token, ascendingOrder = true,
            ))
            return mapOf("records" to page.records.map(encode), "nextPageToken" to page.pageToken)
        }
        return when (kind) {
            "weight" -> read(WeightRecord::class) { r -> envelope(r, kind, r.time, r.time, r.zoneOffset?.totalSeconds,
                mapOf("grams" to r.weight.inGrams.roundToLong())) }
            "heart" -> read(HeartRateRecord::class) { r -> envelope(r, kind, r.startTime, r.endTime, r.startZoneOffset?.totalSeconds,
                mapOf("samples" to r.samples.map { mapOf("timeMs" to it.time.toEpochMilli(), "bpm" to it.beatsPerMinute) })) }
            "sleep" -> read(SleepSessionRecord::class) { r -> envelope(r, kind, r.startTime, r.endTime, r.startZoneOffset?.totalSeconds,
                mapOf("title" to r.title, "notes" to r.notes, "stages" to r.stages.map {
                    mapOf("startMs" to it.startTime.toEpochMilli(), "endMs" to it.endTime.toEpochMilli(), "stage" to it.stage)
                })) }
            "exercise" -> read(ExerciseSessionRecord::class) { r -> envelope(r, kind, r.startTime, r.endTime, r.startZoneOffset?.totalSeconds,
                mapOf("type" to r.exerciseType, "title" to r.title, "notes" to r.notes,
                    "label" to when (r.exerciseType) {
                        ExerciseSessionRecord.EXERCISE_TYPE_RUNNING -> "Carrera"
                        ExerciseSessionRecord.EXERCISE_TYPE_WALKING -> "Caminata"
                        ExerciseSessionRecord.EXERCISE_TYPE_BIKING -> "Ciclismo"
                        ExerciseSessionRecord.EXERCISE_TYPE_STRENGTH_TRAINING -> "Fuerza"
                        else -> "Ejercicio"
                    },
                    "segments" to r.segments.map { mapOf("startMs" to it.startTime.toEpochMilli(),
                        "endMs" to it.endTime.toEpochMilli(), "type" to it.segmentType, "reps" to it.repetitions) })) }
            "nutrition" -> read(NutritionRecord::class) { r -> envelope(r, kind, r.startTime, r.endTime, r.startZoneOffset?.totalSeconds,
                mapOf("name" to r.name, "mealType" to r.mealType, "energyMilliKcal" to r.energy?.inKilocalories?.times(1000)?.roundToLong(),
                    "proteinMilliGrams" to r.protein?.inGrams?.times(1000)?.roundToLong(),
                    "carbsMilliGrams" to r.totalCarbohydrate?.inGrams?.times(1000)?.roundToLong(),
                    "fatMilliGrams" to r.totalFat?.inGrams?.times(1000)?.roundToLong())) }
            "distance" -> read(DistanceRecord::class) { r -> envelope(r, kind, r.startTime, r.endTime, r.startZoneOffset?.totalSeconds,
                mapOf("millimeters" to (r.distance.inMeters * 1000).roundToLong())) }
            else -> error("Categoría desconocida")
        }
    }

    private fun envelope(r: Record, kind: String, start: Instant, end: Instant, offsetSeconds: Int?, data: Map<String, Any?>) = mapOf(
        "version" to 1, "kind" to kind, "sourcePackage" to r.metadata.dataOrigin.packageName,
        "externalId" to r.metadata.id, "startMs" to start.toEpochMilli(), "endMs" to end.toEpochMilli(),
        "offsetMinutes" to ((offsetSeconds ?: ZoneId.systemDefault().rules.getOffset(start).totalSeconds) / 60),
        "offsetDerived" to (offsetSeconds == null),
        "modifiedMs" to r.metadata.lastModifiedTime.toEpochMilli(), "data" to data,
    )

    private suspend fun dailyTotals(c: HealthConnectClient, call: MethodCall, kind: String): Map<String, Any?> {
        val zone = ZoneId.systemDefault()
        val first = LocalDate.parse(call.argument<String>("pageToken") ?: requireNotNull(call.argument<String>("startDay")))
        val end = LocalDate.parse(requireNotNull(call.argument<String>("endDayExclusive")))
        require(first < end)
        val last = minOf(first.plusDays(31), end)
        val days = c.aggregateGroupByPeriod(AggregateGroupByPeriodRequest(
            metrics = if (kind == "steps") setOf(StepsRecord.COUNT_TOTAL) else setOf(DistanceRecord.DISTANCE_TOTAL),
            timeRangeFilter = TimeRangeFilter.between(first.atStartOfDay(), last.atStartOfDay()),
            timeRangeSlicer = Period.ofDays(1), dataOriginFilter = setOf(DataOrigin(SAMSUNG)),
        ))
        val readAt = Instant.now().toEpochMilli()
        val records = days.mapNotNull { day ->
            val count = if (kind == "steps") day.result[StepsRecord.COUNT_TOTAL] else null
            val distance = if (kind == "distance") day.result[DistanceRecord.DISTANCE_TOTAL]?.inMeters?.times(1000)?.roundToLong() else null
            if (count == null && distance == null) return@mapNotNull null
            val start = day.startTime.atZone(zone)
            mapOf("version" to 1, "kind" to kind, "sourcePackage" to SAMSUNG,
                "externalId" to "$kind-day:${day.startTime.toLocalDate()}",
                "startMs" to start.toInstant().toEpochMilli(), "endMs" to day.endTime.atZone(zone).toInstant().toEpochMilli(),
                "offsetMinutes" to start.offset.totalSeconds / 60, "modifiedMs" to readAt,
                "data" to mapOf((if (kind == "steps") "count" else "millimeters") to (count ?: distance),
                    "day" to day.startTime.toLocalDate().toString(), "aggregation" to "health-connect"))
        }
        return mapOf("records" to records, "nextPageToken" to if (last < end) last.toString() else null)
    }

    companion object {
        const val SAMSUNG = "com.sec.android.app.shealth"
        private val WAITING = Any()
    }
}
