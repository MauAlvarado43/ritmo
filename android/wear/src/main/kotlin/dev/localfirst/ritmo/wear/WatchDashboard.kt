package dev.localfirst.ritmo.wear

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import kotlin.math.roundToInt

object WatchDashboard {
    fun load(context:Context,now:Long):JSONObject {
        val dao=PulseStore.db(context).training()
        val catalog=dao.get("catalog")?.let {JSONObject(it.payloadJson)} ?: JSONObject().put("routines",JSONArray()).put("menus",JSONArray())
        val day=LocalDate.now().toString()
        val summary=catalog.optJSONObject("summary")?.takeIf {it.optString("day")==day} ?: JSONObject().put("day",day)
        val activities=mutableMapOf<String,JSONObject>()
        for(a in summary.optJSONArray("activities")?.objects() ?: emptyList())activities[a.getString("id")]=a
        for(record in dao.sessions()) {
            val s=JSONObject(record.payloadJson).getJSONObject("session")
            if(s.optString("performedOn")!=day || !s.isNull("deletedAtMs"))continue
            if(s.optString("owner","watch")=="phone")continue
            val es=s.optJSONArray("exercises")?.objects() ?: emptyList()
            var planned=0;var actual=0
            for(e in es) {
                if(e.isNull("targetSets") || e.isNull("targetReps"))continue
                planned+=e.getInt("targetSets")*e.getInt("targetReps")
                actual+=e.getJSONArray("sets").objects().take(e.getInt("targetSets")).sumOf {it.getInt("repetitions").coerceAtMost(e.getInt("targetReps"))}
            }
            val id=s.getString("id")
            val existing=activities[id]
            if(existing==null && record.acknowledgedRevision>=record.revision && summary.optLong("checkedAtMs")>=s.optLong("updatedAtMs"))continue
            if(existing==null || record.revision>existing.optInt("revision"))activities[id]=JSONObject().put("id",id).put("kind",if(es.isEmpty())"run" else "workout")
                .put("elapsedMs",s.getLong("elapsedMs")).put("timerStartedAtMs",if(s.isNull("timerStartedAtMs"))JSONObject.NULL else s.getLong("timerStartedAtMs"))
                .put("score",if(planned==0)JSONObject.NULL else (100.0*actual/planned).roundToInt()).put("revision",record.revision)
        }
        summary.put("activityMinutes",activities.values.sumOf {TrainingSession.elapsed(it,now)}/60000)
        val scores=activities.values.filter {!it.isNull("score")}.map {it.getInt("score")}
        summary.put("score",if(scores.isEmpty())JSONObject.NULL else scores.average().roundToInt())
        val mealIds=summary.optJSONArray("mealIds")?.let {a->(0 until a.length()).map {a.getString(it)}.toSet()} ?: emptySet()
        val waterIds=summary.optJSONArray("waterIds")?.let {a->(0 until a.length()).map {a.getString(it)}.toSet()} ?: emptySet()
        var kcal=summary.optInt("kcal",0);var water=summary.optInt("waterMl",0)
        var lastBody:JSONObject?=null
        for(record in dao.pending().filter {it.kind=="entry"}) {
            val entry=JSONObject(record.payloadJson).getJSONObject("entry")
            if(entry.getString("performedOn")!=day)continue
            val data=entry.getJSONObject("data")
            when(entry.getString("type")) {
                "meal" -> if(entry.getString("id") !in mealIds)kcal+=data.getInt("kcal")
                "water" -> if(entry.getString("id") !in waterIds)water+=data.getInt("amountMl")
                "body" -> if(lastBody==null || entry.getLong("recordedAtMs")>lastBody.getLong("recordedAtMs"))lastBody=entry
            }
        }
        summary.put("kcal",kcal).put("waterMl",water)
        catalog.put("summary",summary)
        if(lastBody!=null)catalog.put("lastMeasures",lastBody.getJSONObject("data"))
        return catalog
    }
}
