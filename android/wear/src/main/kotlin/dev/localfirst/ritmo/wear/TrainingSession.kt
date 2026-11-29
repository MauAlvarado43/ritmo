package dev.localfirst.ritmo.wear

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.ZoneId
import java.util.UUID
import kotlin.math.max

/** Pure session transitions: actual sets, stable IDs and durable timer state. */
object TrainingSession {
    fun newSession(routine: JSONObject?, device: String, now: Long): JSONObject {
        val local = Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault())
        val exercises = JSONArray()
        routine?.getJSONArray("exercises")?.let { source ->
            for (i in 0 until source.length()) {
                val plan = source.getJSONObject(i)
                exercises.put(JSONObject().put("id", UUID.randomUUID().toString())
                    .put("name", plan.getString("name")).put("muscleGroup", plan.getString("muscleGroup"))
                    .put("position", i).put("createdAtMs", now)
                    .put("targetSets", plan.getInt("targetSets"))
                    .put("targetReps", plan.getInt("targetReps"))
                    .put("lastReps", plan.optInt("lastReps", plan.getInt("targetReps")))
                    .put("defaultMilliLb", plan.getInt("defaultMilliLb"))
                    .put("lastMilliLb", plan.optInt("lastMilliLb", plan.getInt("defaultMilliLb")))
                    .put("sets", JSONArray()))
            }
        }
        val groups = (0 until exercises.length()).map { exercises.getJSONObject(it).getString("muscleGroup") }.distinct()
        return JSONObject().put("version", 2).put("kind", if (routine == null) "run" else "workout")
            .put("session", JSONObject().put("id", UUID.randomUUID().toString())
                .put("originDeviceId", device).put("title", routine?.getString("name") ?: "Carrera del reloj")
                .put("status", "in_progress").put("revision", 1).put("startedAtMs", now)
                .put("createdAtMs", now).put("updatedAtMs", now)
                .put("startedOffsetMinutes", local.offset.totalSeconds / 60)
                .put("performedOn", local.toLocalDate().toString())
                .put("focus", groups.joinToString(" + ")).put("routineId", routine?.getString("id") ?: JSONObject.NULL)
                .put("completedAtMs", JSONObject.NULL).put("elapsedMs", 0L).put("timerStartedAtMs", now)
                .put("distanceMm", 0L).put("exercises", exercises)
                .put("uiPhase", "pick").put("selectedExerciseId",JSONObject.NULL).put("restElapsedMs",0L)
                .put("exerciseWindows",JSONArray())
                .put("owner","watch").put("ownerGeneration",0).put("writerDeviceId",device)
                .put("segments", JSONArray()).put("currentSegmentId", UUID.randomUUID().toString()))
    }
    fun elapsed(session: JSONObject, now: Long): Long = session.getLong("elapsedMs") +
        if (session.isNull("timerStartedAtMs")) 0L else (now - session.getLong("timerStartedAtMs")).coerceIn(0L, 31536000000L)

    fun toggle(session: JSONObject, now: Long) {
        require(session.getString("status") == "in_progress") { "La sesión ya terminó." }
        val running = !session.isNull("timerStartedAtMs")
        if (running) closeSegment(session, now) else session.put("currentSegmentId", UUID.randomUUID().toString())
        session.put("elapsedMs", elapsed(session, now))
        session.put("timerStartedAtMs", if (running) JSONObject.NULL else max(now, session.getLong("updatedAtMs")))
        bump(session, now)
    }
    fun addSet(session: JSONObject, exerciseId: String, reps: Int, milliLb: Int, now: Long) {
        require(session.getString("status") == "in_progress" && reps in 1..1000 && milliLb in 0..4400000) { "Revisa las reps (1–1000) y la carga (0–4400 lb)." }
        val exercises = session.getJSONArray("exercises")
        val e = (0 until exercises.length()).map { exercises.getJSONObject(it) }.single { it.getString("id") == exerciseId }
        val sets = e.getJSONArray("sets")
        sets.put(JSONObject().put("id", UUID.randomUUID().toString()).put("position", sets.length())
            .put("repetitions", reps).put("weightMilliLb", milliLb)
            .put("weightGrams", (milliLb.toLong() * 45359237L + 50000000L) / 100000000L)
            .put("recordedAtMs", max(now, session.getLong("updatedAtMs"))))
        // Reuse actual values for the next set; never create an unperformed set.
        e.put("lastReps", reps).put("lastMilliLb", milliLb)
        session.put("selectedExerciseId",exerciseId).put("uiPhase",if(!e.isNull("targetSets") && sets.length()>=e.getInt("targetSets")) "done" else "rest")
            .put("restElapsedMs",elapsed(session,now))
        bump(session, now)
    }
    fun choose(session:JSONObject,exerciseId:String?,now:Long,extra:Boolean=false) {
        require(session.getString("status")=="in_progress")
        val windows=session.optJSONArray("exerciseWindows") ?: JSONArray().also { session.put("exerciseWindows",it) }
        val at=max(now,session.getLong("updatedAtMs"))
        if(windows.length()>0) { val last=windows.getJSONObject(windows.length()-1);if(last.isNull("endMs"))last.put("endMs",max(at,last.getLong("startMs"))) }
        if(exerciseId!=null)windows.put(JSONObject().put("exerciseId",exerciseId).put("startMs",at).put("endMs",JSONObject.NULL))
        val e=session.getJSONArray("exercises").let {es->(0 until es.length()).map {es.getJSONObject(it)}.firstOrNull {it.getString("id")==exerciseId}}
        require(exerciseId==null || e!=null)
        val complete=e!=null && e.getJSONArray("sets").length()>=e.optInt("targetSets",Int.MAX_VALUE)
        session.put("selectedExerciseId",exerciseId ?: JSONObject.NULL).put("uiPhase",if(e==null) "pick" else if(complete && !extra) "done" else "record").put("extraSet",extra)
        bump(session,now)
    }
    fun finish(envelope: JSONObject, now: Long, distanceMm: Long = 0) {
        val s = envelope.getJSONObject("session")
        if (s.getString("status") == "completed") return
        if (envelope.getString("kind") == "workout") {
            val es = s.getJSONArray("exercises")
            require((0 until es.length()).any { es.getJSONObject(it).getJSONArray("sets").length() > 0 }) { "Registra al menos una serie antes de terminar, o descarta la sesión." }
        }
        require(distanceMm in 0..1000000000L) { "La distancia debe estar entre 0 y 1000 km." }
        val elapsed = elapsed(s, now)
        if(envelope.getString("kind")=="run")require(elapsed > 0) { "Inicia el cronómetro antes de guardar la carrera." }
        closeSegment(s, now)
        closeExercise(s,now)
        s.put("elapsedMs", elapsed).put("timerStartedAtMs", JSONObject.NULL)
            .put("status", "completed").put("completedAtMs", max(now, s.getLong("updatedAtMs")))
            .put("distanceMm", distanceMm)
        bump(s, now)
    }
    private fun closeSegment(s: JSONObject, now: Long) {
        if (s.isNull("timerStartedAtMs")) return
        s.getJSONArray("segments").put(JSONObject().put("id", s.getString("currentSegmentId"))
            .put("startAtMs", s.getLong("timerStartedAtMs")).put("endAtMs", max(now, s.getLong("updatedAtMs"))))
    }
    fun discard(envelope: JSONObject, now: Long) {
        val s=envelope.getJSONObject("session")
        closeSegment(s,now)
        closeExercise(s,now)
        s.put("elapsedMs",elapsed(s,now)).put("timerStartedAtMs",JSONObject.NULL)
            .put("deletedAtMs",max(now,s.getLong("updatedAtMs")))
            .put("status","completed").put("completedAtMs",max(now,s.getLong("updatedAtMs")))
        bump(s,now)
    }
    private fun bump(s: JSONObject, now: Long) {
        s.put("updatedAtMs", max(now, s.getLong("updatedAtMs"))).put("revision", s.getInt("revision") + 1)
    }
    fun touch(s:JSONObject,now:Long) {bump(s,now)}
    private fun closeExercise(s:JSONObject,now:Long) {
        val windows=s.optJSONArray("exerciseWindows") ?: return
        if(windows.length()>0) {val last=windows.getJSONObject(windows.length()-1);if(last.isNull("endMs"))last.put("endMs",max(now,s.getLong("updatedAtMs")))}
    }
    fun yieldToPhone(s:JSONObject,now:Long,device:String) {
        require(s.optString("owner","watch")=="watch")
        val at=max(now,s.getLong("updatedAtMs"))
        val running=!s.isNull("timerStartedAtMs")
        closeSegment(s,at)
        s.put("elapsedMs",elapsed(s,at)).put("timerStartedAtMs",if(running)at else JSONObject.NULL)
            .put("currentSegmentId",UUID.randomUUID().toString()).put("owner","phone")
            .put("ownerGeneration",s.optInt("ownerGeneration",0)+1).put("writerDeviceId",device)
        bump(s,at)
    }
    fun clock(ms: Long): String {
        val sec = ms / 1000
        return "%02d:%02d:%02d".format(sec / 3600, sec / 60 % 60, sec % 60)
    }
}
