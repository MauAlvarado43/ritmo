package dev.localfirst.fitness_local_first

import android.content.Context
import com.google.android.gms.tasks.Tasks
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

object WatchBridge {
    fun attach(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "dev.localfirst.fitness/watch").setMethodCallHandler { call, result ->
            val client = Wearable.getDataClient(context)
            when (call.method) {
                "readSessions" -> client.dataItems.addOnSuccessListener { buffer ->
                    try {
                        val samples = mutableListOf<Map<String, String>>()
                        for (item in buffer) {
                            if (!(item.uri.path ?: "").startsWith("/fitness/v2/session/")) continue
                            val map = DataMapItem.fromDataItem(item).dataMap
                            val payload = map.getString("payloadJson") ?: continue
                            if (payload.toByteArray(Charsets.UTF_8).size > 90000) continue
                            samples.add(mapOf("payloadJson" to payload, "sha256" to (map.getString("sha256") ?: ""), "path" to (item.uri.path ?: "")))
                        }
                        result.success(samples)
                    } catch (e: Exception) { result.error("INVALID_SESSION", "Datos del reloj inválidos.", null) }
                    finally { buffer.release() }
                }.addOnFailureListener { result.error("WATCH_UNAVAILABLE", "Reloj no disponible; se reintentará automáticamente.", null) }
                "publishCatalog", "ackSession" -> {
                    try {
                        val values = call.arguments as Map<*, *>
                        val request = if (call.method == "publishCatalog") {
                            val payload = values["payloadJson"] as String
                            require(payload.toByteArray(Charsets.UTF_8).size <= 90000)
                            PutDataMapRequest.create("/fitness/v2/catalog").apply { dataMap.putString("payloadJson", payload); dataMap.putString("sha256", values["sha256"] as String) }
                        } else {
                            val id = values["id"] as String
                            require(id.matches(Regex("[0-9a-f-]{36}")))
                            PutDataMapRequest.create("/fitness/v2/ack/$id").apply {
                                dataMap.putInt("revision", values["revision"] as Int)
                                dataMap.putString("sha256", values["sha256"] as String)
                                dataMap.putString("status", values["status"] as String)
                            }
                        }
                        client.putDataItem(request.asPutDataRequest().setUrgent()).addOnSuccessListener { result.success(null) }.addOnFailureListener { result.error("SYNC_FAILED", "Se reintentará el envío automáticamente.", null) }
                    } catch(e: Exception) { result.error("INVALID_TRANSFER", "Transferencia inválida o demasiado grande.", null) }
                }
                "readPulse" -> client.dataItems.addOnSuccessListener { buffer ->
                    try {
                        val samples = mutableListOf<Map<String, String>>()
                        for (item in buffer) {
                            if (samples.size >= 200) break
                            val path = item.uri.path ?: continue
                            if (!path.startsWith("/fitness/v1/pulse/")) continue
                            val map = DataMapItem.fromDataItem(item).dataMap
                            val payload = map.getString("payloadJson") ?: continue
                            val hash = map.getString("sha256") ?: continue
                            if (payload.length > 4096) continue
                            samples.add(mapOf("payloadJson" to payload, "sha256" to hash, "path" to path))
                        }
                        result.success(samples)
                    } catch (e: Exception) {
                        result.error("INVALID_PULSE", "Lecturas del reloj no válidas.", null)
                    } finally { buffer.release() }
                }.addOnFailureListener { result.error("WATCH_UNAVAILABLE", "No se pudo leer el reloj.", null) }
                "ackPulse" -> {
                    try {
                        val items = call.arguments as List<*>
                        require(items.size <= 200)
                        val tasks = items.map { value ->
                            val item = value as Map<*, *>
                            val id = JSONObject(item["payloadJson"] as String).getString("id")
                            require(id.matches(Regex("[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}")))
                            val hash = item["sha256"] as String
                            require(hash.matches(Regex("[0-9a-f]{64}")))
                            val request = PutDataMapRequest.create("/fitness/v1/pulse-ack/$id")
                            request.dataMap.putString("sha256", hash)
                            client.putDataItem(request.asPutDataRequest().setUrgent())
                        }
                        Tasks.whenAll(tasks).addOnSuccessListener { result.success(null) }
                            .addOnFailureListener { result.error("ACK_FAILED", "Se reintentará la confirmación al reloj.", null) }
                    } catch (e: Exception) { result.error("INVALID_ACK", "Confirmación inválida.", null) }
                }
                else -> result.notImplemented()
            }
        }
    }
}
