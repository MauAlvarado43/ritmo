package dev.localfirst.fitness_local_first

import android.content.Context
import android.net.Uri
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await

/**
 * The phone's side of the watch. `/magnesia/state` goes to the watch with the routines; `/magnesia/log/ID` comes back
 * with each session. Google keeps both until they are delivered, so neither device has to be near when they are sent.
 */
class WatchLink(private val context: Context, messenger: BinaryMessenger) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val channel = MethodChannel(messenger, "magnesia/watch")
    private val data = Wearable.getDataClient(context)
    private val listener = DataClient.OnDataChangedListener { events ->
        if (events.any { it.dataItem.uri.path.orEmpty().startsWith(LOG) }) scope.launch { channel.invokeMethod("arrived", null) }
    }

    init {
        channel.setMethodCallHandler { call, result ->
            scope.launch {
                try {
                    result.success(handle(call))
                } catch (e: Exception) {
                    result.error("WATCH", e.message, null)
                }
            }
        }
        data.addListener(listener)
    }

    private suspend fun handle(call: MethodCall): Any? = when (call.method) {
        "send" -> {
            val request = PutDataMapRequest.create(STATE).apply { dataMap.putString("json", call.arguments as String) }
            data.putDataItem(request.asPutDataRequest().setUrgent()).await()
            Wearable.getCapabilityClient(context).getCapability("magnesia_watch", CapabilityClient.FILTER_REACHABLE).await().nodes.isNotEmpty()
        }
        "collect" -> {
            val items = data.dataItems.await()
            try {
                items.filter { it.uri.path.orEmpty().startsWith(LOG) }
                    .map { mapOf("uri" to it.uri.toString(), "data" to DataMapItem.fromDataItem(it).dataMap.getString("json")) }
            } finally {
                items.release()
            }
        }
        // Saved on the phone: taking it away tells the watch it can forget its copy.
        "done" -> data.deleteDataItems(Uri.parse(call.arguments as String)).await()
        else -> null
    }

    fun close() {
        data.removeListener(listener)
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private companion object {
        const val STATE = "/magnesia/state"
        const val LOG = "/magnesia/log/"
    }
}
