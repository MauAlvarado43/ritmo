package dev.localfirst.ritmo.wear.service

import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.WearableListenerService
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.data.STATE

/** Receives the routines even when the app is closed. */
class PhoneService : WearableListenerService() {
    override fun onDataChanged(events: DataEventBuffer) {
        Gym.open(this)
        events
            .filter { it.type == DataEvent.TYPE_CHANGED && it.dataItem.uri.path == STATE }
            .forEach { e ->
                DataMapItem.fromDataItem(e.dataItem).dataMap.getString("json")?.let { json ->
                    mainExecutor.execute { Gym.receive(json) }
                }
            }
    }
}
