package dev.localfirst.ritmo.wear

import android.content.Context
import android.net.Uri
import com.google.android.gms.wearable.*
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.tasks.await
import org.json.JSONObject
import java.security.MessageDigest

object TrainingStore {
    private val transport = Mutex()
    fun hash(payload: String) = MessageDigest.getInstance("SHA-256").digest(payload.toByteArray(Charsets.UTF_8))
        .joinToString("") { "%02x".format(it) }
    fun active(context: Context): JSONObject? = PulseStore.db(context).training().sessions()
        .map { JSONObject(it.payloadJson) }.firstOrNull { it.getJSONObject("session").getString("status") == "in_progress" }
        ?: PulseStore.db(context).training().get("phone-mirror")?.let { JSONObject(it.payloadJson) }?.takeIf {it.getJSONObject("session").optString("status")=="in_progress"}
    fun catalog(context: Context): List<JSONObject> {
        val record = PulseStore.db(context).training().get("catalog") ?: return emptyList()
        val routines = JSONObject(record.payloadJson).getJSONArray("routines")
        return (0 until routines.length()).map { routines.getJSONObject(it) }
    }
    fun selection(context: Context, sessionId: String): String? {
        val record=PulseStore.db(context).training().get("selection") ?: return null
        val json=JSONObject(record.payloadJson)
        return if(json.getString("sessionId") == sessionId && !json.isNull("exerciseId")) json.getString("exerciseId") else null
    }
    fun selectExercise(context: Context, sessionId: String, exerciseId: String?) {
        val payload=JSONObject().put("sessionId",sessionId).put("exerciseId",exerciseId ?: JSONObject.NULL).toString()
        PulseStore.db(context).training().save(TrainingRecord().apply {id="selection";kind="ui";payloadJson=payload;sha256=hash(payload)})
    }
    fun start(context: Context, routine: JSONObject?): JSONObject {
        var result: JSONObject? = null
        PulseStore.db(context).runInTransaction {
            result = active(context) ?: TrainingSession.newSession(routine, PulseStore.device(context), System.currentTimeMillis()).also { envelope ->
                val es=envelope.getJSONObject("session").getJSONArray("exercises")
                val prior=PulseStore.db(context).training().sessions().map { JSONObject(it.payloadJson).getJSONObject("session") }.filter { it.isNull("deletedAtMs") }
                for(i in 0 until es.length()) {
                    val exercise=es.getJSONObject(i)
                    val plan=routine!!.getJSONArray("exercises").getJSONObject(i)
                    var lastAt=plan.optLong("lastRecordedAtMs",0L)
                    for(old in prior) {
                        val oldExercises=old.getJSONArray("exercises")
                        for(j in 0 until oldExercises.length()) {
                            val oldExercise=oldExercises.getJSONObject(j)
                            if(oldExercise.getString("name").trim().lowercase() != exercise.getString("name").trim().lowercase() || oldExercise.getString("muscleGroup") != exercise.getString("muscleGroup")) continue
                            val sets=oldExercise.getJSONArray("sets")
                            for(k in 0 until sets.length()) {
                                val set=sets.getJSONObject(k)
                                if(set.getLong("recordedAtMs") >= lastAt) {
                                    lastAt=set.getLong("recordedAtMs")
                                    exercise.put("lastReps",set.getInt("repetitions")).put("lastMilliLb",set.getInt("weightMilliLb"))
                                }
                            }
                        }
                    }
                }
                save(context,envelope)
            }
        }
        TrainingSyncWorker.enqueue(context)
        return result!!
    }
    fun change(context: Context, id: String, edit: (JSONObject) -> Unit): JSONObject {
        lateinit var result: JSONObject
        PulseStore.db(context).runInTransaction {
            result = JSONObject(requireNotNull(PulseStore.db(context).training().get(id)).payloadJson)
            require(result.getJSONObject("session").optString("owner","watch")=="watch") {"El teléfono tiene el control. Solicítalo antes de registrar."}
            edit(result)
            save(context, result)
        }
        TrainingSyncWorker.enqueue(context)
        return result
    }
    private fun save(context: Context, envelope: JSONObject) {
        val s = envelope.getJSONObject("session")
        val payload = envelope.toString()
        require(payload.toByteArray(Charsets.UTF_8).size <= 90000) { "Sesión demasiado grande para sincronizar." }
        val old = PulseStore.db(context).training().get(s.getString("id"))
        PulseStore.db(context).training().save(TrainingRecord().apply {
            id = s.getString("id"); kind = "session"; payloadJson = payload
            sha256 = hash(payload); revision = s.getInt("revision")
            acknowledgedRevision = old?.acknowledgedRevision ?: 0
        })
    }
    fun acceptCatalog(context: Context, payload: String, hash: String) {
        require(payload.toByteArray(Charsets.UTF_8).size <= 90000 && hash(payload) == hash)
        val json = JSONObject(payload)
        require(json.getInt("version") == 2)
        val routines = json.getJSONArray("routines")
        for (i in 0 until routines.length()) {
            val r = routines.getJSONObject(i)
            require(r.getString("id").matches(Regex("[0-9a-f-]{36}")) && r.getString("name").length in 1..100)
            val es = r.getJSONArray("exercises"); require(es.length() in 1..100)
            for (j in 0 until es.length()) {
                val e = es.getJSONObject(j)
                require(e.getInt("targetSets") in 1..50 && e.getInt("targetReps") in 1..1000 && e.getInt("defaultMilliLb") in 0..4400000)
            }
        }
        PulseStore.db(context).runInTransaction {
        PulseStore.db(context).training().save(TrainingRecord().apply { id="catalog"; kind="catalog"; payloadJson=payload; sha256=hash })
        val dao=PulseStore.db(context).training()
        val incoming=json.optJSONObject("activeSession")
        if(incoming==null)dao.remove("phone-mirror") else {
            val s=incoming.getJSONObject("session")
            if(s.optString("owner","phone")=="watch" && s.optString("writerDeviceId")==PulseStore.device(context)) {
                val existing=dao.get(s.getString("id"))?.let {JSONObject(it.payloadJson).getJSONObject("session")}
                if(existing==null || s.optInt("ownerGeneration")>existing.optInt("ownerGeneration")) {
                    val owned=active(context)
                    require(owned==null || owned.getJSONObject("session").getString("id")==s.getString("id")) {"Ya hay otra sesión local. Finalízala antes de recibir el control."}
                    val content=incoming.toString()
                    dao.save(TrainingRecord().apply {id=s.getString("id");kind="session";payloadJson=content;sha256=hash(content);revision=s.getInt("revision");acknowledgedRevision=revision})
                    dao.remove("phone-mirror")
                }
            } else if(s.optString("owner","phone")=="phone") {
                val content=incoming.toString()
                dao.save(TrainingRecord().apply {id="phone-mirror";kind="mirror";payloadJson=content;sha256=hash(content)})
            }
        }
        val deleted=json.optJSONArray("deletedActivities")
        if(deleted!=null)for(i in 0 until deleted.length()) {
            val id=deleted.getString(i);val record=dao.get(id) ?: continue
            if(record.kind!="session")continue
            val envelope=JSONObject(record.payloadJson);val s=envelope.getJSONObject("session")
            if(s.isNull("deletedAtMs")) {TrainingSession.discard(envelope,System.currentTimeMillis());save(context,envelope)}
        }
        val handoff=json.optJSONObject("handoffToPhone")
        if(handoff!=null) {
            val id=handoff.getString("activityId")
            val record=dao.get(id)
            if(record!=null && record.kind=="session") {
                val envelope=JSONObject(record.payloadJson);val s=envelope.getJSONObject("session")
                if(s.optString("owner","watch")=="watch" && s.optInt("ownerGeneration")==handoff.getInt("ownerGeneration") && s.getString("status")=="in_progress") {
                    TrainingSession.yieldToPhone(s,System.currentTimeMillis(),handoff.getString("writerDeviceId"))
                    save(context,envelope)
                }
            }
        }
        }
    }

    suspend fun acceptAck(context: Context, id: String, revision: Int, hash: String, status: String) {
        val dao = PulseStore.db(context).training()
        if (dao.ack(id, revision, hash) == 0) return
        val acknowledged=dao.get(id)
        if(acknowledged.kind=="session" && JSONObject(acknowledged.payloadJson).getJSONObject("session").optString("owner","watch")=="phone") {
            acknowledged.kind="archived";dao.save(acknowledged)
        }
        if (status == "discarded") {
            val row = dao.get(id)
            val envelope = JSONObject(row.payloadJson)
            val s = envelope.getJSONObject("session")
            // A user-confirmed discard must also release the local active slot.
            s.put("status", "completed").put("completedAtMs", s.getLong("updatedAtMs")).put("deletedAtMs",s.getLong("updatedAtMs"))
                .put("elapsedMs", TrainingSession.elapsed(s, s.getLong("updatedAtMs"))).put("timerStartedAtMs", JSONObject.NULL)
            row.payloadJson = envelope.toString(); row.sha256 = hash(row.payloadJson)
            dao.save(row)
            PulseUi.message.value = "Sesión descartada desde el teléfono."
            if(PulseUi.active.value) context.startService(android.content.Intent(context, PulseService::class.java).setAction("STOP"))
        }
        val client=Wearable.getDataClient(context)
        client.deleteDataItems(Uri.parse("wear://*/fitness/v2/session/$id")).await()
        client.deleteDataItems(Uri.parse("wear://*/fitness/v2/ack/$id")).await()
    }
    fun requestControl(context:Context,envelope:JSONObject) {
        val s=envelope.getJSONObject("session")
        val dao=PulseStore.db(context).training()
        if(dao.pending().any {it.kind=="control" && JSONObject(it.payloadJson).optString("activityId")==s.getString("id")})return
        val id=java.util.UUID.randomUUID().toString()
        val payload=JSONObject().put("version",1).put("kind","control").put("action","take-watch").put("id",id)
            .put("activityId",s.getString("id")).put("ownerGeneration",s.optInt("ownerGeneration",0)).put("originDeviceId",PulseStore.device(context)).toString()
        dao.save(TrainingRecord().apply {this.id=id;kind="control";payloadJson=payload;sha256=hash(payload);revision=1})
        TrainingSyncWorker.enqueue(context)
    }
    suspend fun flush(context: Context) = transport.withLock {
        if(PulseStore.transportDisabled(context))return@withLock
        val client = Wearable.getDataClient(context)
        val buffer = client.dataItems.await()
        val incoming = mutableListOf<Triple<String, DataMap, String>>()
        try { for(item in buffer) {
            val path=item.uri.path ?: continue
            if(path == "/fitness/v2/catalog" || path.startsWith("/fitness/v2/ack/")) incoming.add(Triple(path,DataMapItem.fromDataItem(item).dataMap,item.uri.lastPathSegment ?: ""))
        }} finally { buffer.release() }
        for ((path, map, id) in incoming) {
            if(path == "/fitness/v2/catalog") acceptCatalog(context,map.getString("payloadJson") ?: continue,map.getString("sha256") ?: continue)
            else acceptAck(context,id,map.getInt("revision"),map.getString("sha256") ?: continue,map.getString("status") ?: "")
        }
        for(record in PulseStore.db(context).training().pending()) {
            val request=PutDataMapRequest.create("/fitness/v2/session/${record.id}")
            request.dataMap.putString("payloadJson",record.payloadJson); request.dataMap.putString("sha256",record.sha256)
            client.putDataItem(request.asPutDataRequest().setUrgent()).await()
        }
    }
}
