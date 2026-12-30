package dev.localfirst.ritmo.wear.data

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import java.io.File
import java.time.LocalDate
import java.util.UUID
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.Plan
import dev.localfirst.ritmo.wear.model.Routine
import dev.localfirst.ritmo.wear.model.phoneLog
import dev.localfirst.ritmo.wear.model.readActive
import dev.localfirst.ritmo.wear.model.toJson
import dev.localfirst.ritmo.wear.model.waterLog
import dev.localfirst.ritmo.wear.service.TrainingService
import org.json.JSONObject

/** Where the phone leaves the routines, and where the watch leaves what is done. */
const val STATE = "/magnesia/state"
private const val LOG = "/magnesia/log/"

/** What the watch knows, on its own disk. The phone does not have to be near. */
object Gym {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private lateinit var app: Context
    private val planFile
        get() = File(app.filesDir, "plan.json")

    private val activeFile
        get() = File(app.filesDir, "active.json")

    private val waiting
        get() = File(app.filesDir, "waiting").apply { mkdirs() }

    var plan by mutableStateOf(Plan())
        private set

    var active by mutableStateOf<Active?>(null)
        private set

    var bpm by mutableStateOf<Int?>(null)

    /** The one that just ended, to show its summary. */
    var finished by mutableStateOf<Active?>(null)

    fun open(context: Context) {
        if (::app.isInitialized) return
        app = context.applicationContext
        plan = runCatching { Plan.of(planFile.readText()) }.getOrDefault(Plan())
        active = runCatching { readActive(JSONObject(activeFile.readText())) }.getOrNull()
        scope.launch {
            fetch()
            send()
        }
    }

    fun receive(json: String) {
        runCatching { Plan.of(json) }
            .onSuccess {
                plan = it
                write(planFile, json)
            }
    }

    /**
     * Asks for the last thing the phone left, in case it arrived while the app was not installed.
     */
    private suspend fun fetch() = runCatching {
        val items = Wearable.getDataClient(app).dataItems.await()
        items
            .filter { it.uri.path == STATE }
            .forEach { i -> DataMapItem.fromDataItem(i).dataMap.getString("json")?.let(::receive) }
        items.release()
    }

    fun change(f: (Active) -> Active) {
        val next = active?.let(f) ?: return
        active = next
        write(activeFile, next.toJson().toString())
    }

    fun start(routine: Routine?) =
        begin(
            Active(
                routine = routine?.id,
                name = routine?.name ?: "Entrenamiento",
                items = routine?.items ?: emptyList(),
                started = System.currentTimeMillis(),
            )
        )

    fun run() = begin(Active(run = true, name = "Carrera", started = System.currentTimeMillis()))

    private fun begin(a: Active) {
        active = a
        finished = null
        write(activeFile, a.toJson().toString())
        TrainingService.start(app)
    }

    /** Leaves the session on its way to the phone. With nothing in it, it is just thrown away. */
    fun finish() {
        val a = active ?: return
        val now = System.currentTimeMillis()
        val ended = a.resume(now)
        TrainingService.stop(app)
        val worthIt = if (a.run) a.meters >= 20 else a.done.isNotEmpty()
        if (worthIt) {
            File(waiting, a.id).writeText(ended.phoneLog(now).toString())
            finished = ended.pause(now)
            scope.launch { send() }
        }
        active = null
        bpm = null
        activeFile.delete()
    }

    /** Something small that does not need a session. */
    fun water(ml: Int) {
        val id = UUID.randomUUID().toString()
        File(waiting, id).writeText(waterLog(id, ml, LocalDate.now().toString()).toString())
        scope.launch { send() }
    }

    private suspend fun send() {
        for (f in waiting.listFiles().orEmpty()) runCatching {
            Wearable.getDataClient(app)
                .putDataItem(
                    PutDataMapRequest.create("$LOG${f.name}")
                        .apply { dataMap.putString("json", f.readText()) }
                        .asPutDataRequest()
                        .setUrgent()
                )
                .await()
            // From here Google keeps it until the phone takes it.
            f.delete()
        }
    }

    /**
     * Written aside and moved in one step: running out of battery halfway does not leave half a
     * file.
     */
    private fun write(file: File, text: String) {
        val aside = File(file.path + ".new")
        aside.writeText(text)
        aside.renameTo(file)
    }
}
