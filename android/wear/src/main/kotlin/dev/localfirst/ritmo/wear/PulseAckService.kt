package dev.localfirst.ritmo.wear

import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.WearableListenerService
import kotlinx.coroutines.*

class PulseAckService : WearableListenerService() {
    private val work = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    override fun onDataChanged(events: DataEventBuffer) {
        val acknowledgements = events.filter { it.type == DataEvent.TYPE_CHANGED && (it.dataItem.uri.path ?: "").startsWith("/fitness/v1/pulse-ack/") }.map {
            Pair(it.dataItem.uri.lastPathSegment ?: "", DataMapItem.fromDataItem(it.dataItem).dataMap.getString("sha256") ?: "")
        }
        work.launch { for ((id, hash) in acknowledgements) { runCatching { PulseStore.acceptAck(this@PulseAckService, id, hash) } } }
    }
    override fun onDestroy() { work.cancel(); super.onDestroy() }
}
