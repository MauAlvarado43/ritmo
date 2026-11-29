package dev.localfirst.ritmo.wear

import android.content.Context
import org.json.JSONObject

/** Carries real cumulative metrics across sensor restarts; never estimates from time. */
object DistanceStore {
    fun prepare(context:Context,id:String,reuse:Boolean,token:String) {
        val dao=PulseStore.db(context).training()
        val old=dao.get("distance-meter")?.let {JSONObject(it.payloadJson)}
        if(reuse && old?.optString("sessionId")==id && old.optString("token")==token)return
        val session=dao.get(id)?.let {JSONObject(it.payloadJson).getJSONObject("session")}
        val value=JSONObject().put("sessionId",id).put("token",token).put("baseMm",session?.optLong("distanceMm",0) ?: 0).toString()
        dao.save(TrainingRecord().apply {this.id="distance-meter";kind="ui";payloadJson=value;sha256=TrainingStore.hash(value)})
    }
    fun record(context:Context,id:String,meters:Double,token:String) {
        if(!meters.isFinite() || meters<0)return
        val dao=PulseStore.db(context).training()
        val row=dao.get(id) ?: return
        val envelope=JSONObject(row.payloadJson);val s=envelope.getJSONObject("session")
        if(envelope.getString("kind")!="run" || s.getString("status")!="in_progress" || s.isNull("timerStartedAtMs") || s.optString("owner","watch")!="watch" || s.optString("distanceSource")=="manual")return
        val meter=dao.get("distance-meter")?.let {JSONObject(it.payloadJson)} ?: return
        if(meter.optString("sessionId")!=id || meter.optString("token")!=token)return
        val distance=(meter.optLong("baseMm")+kotlin.math.round(meters*1000).toLong()).coerceIn(0,1000000000)
        if(distance<=s.optLong("distanceMm"))return
        TrainingStore.change(context,id){
            val actual=it.getJSONObject("session")
            val currentMeter=dao.get("distance-meter")?.let {JSONObject(it.payloadJson)}
            val ownerToken="$id:${actual.optInt("ownerGeneration",0)}"
            if(currentMeter?.optString("token")==token && (token==ownerToken || token.startsWith("$ownerToken:")) && actual.getString("status")=="in_progress" && !actual.isNull("timerStartedAtMs") && actual.optString("distanceSource")!="manual") {
                actual.put("distanceMm",distance.coerceAtLeast(actual.optLong("distanceMm"))).put("distanceSource","health-services")
                TrainingSession.touch(actual,System.currentTimeMillis())
            }
        }
    }
}
