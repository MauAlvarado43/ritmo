package dev.localfirst.ritmo.wear

import com.google.android.gms.wearable.*
import kotlinx.coroutines.*

/** Room holds the durable copy; callbacks are hints, recovered again on launch. */
class TrainingSyncService : WearableListenerService() {
    private val work=CoroutineScope(SupervisorJob()+Dispatchers.IO)
    override fun onDataChanged(events: DataEventBuffer) {
        val copies=events.filter { it.type == DataEvent.TYPE_CHANGED }.mapNotNull {
            val path=it.dataItem.uri.path ?: return@mapNotNull null
            if(!path.startsWith("/fitness/v2/")) return@mapNotNull null
            Triple(path,DataMapItem.fromDataItem(it.dataItem).dataMap,it.dataItem.uri.lastPathSegment ?: "")
        }
        work.launch {
            for((path,map,id) in copies) runCatching {
                if(path == "/fitness/v2/catalog") TrainingStore.acceptCatalog(this@TrainingSyncService,map.getString("payloadJson") ?: return@runCatching,map.getString("sha256") ?: return@runCatching)
                if(path.startsWith("/fitness/v2/ack/")) TrainingStore.acceptAck(this@TrainingSyncService,id,map.getInt("revision"),map.getString("sha256") ?: return@runCatching,map.getString("status") ?: "")
            }
            runCatching { TrainingStore.flush(this@TrainingSyncService) }
        }
    }
    override fun onDestroy() {work.cancel();super.onDestroy()}
}
