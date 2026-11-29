package dev.localfirst.ritmo.wear

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.ZoneId
import java.util.UUID

/** Immutable local entries. The exact same UUID/payload is retried until SQLite ACK. */
object DailyEntryStore {
    fun save(context: Context, type: String, data: JSONObject, now: Long = System.currentTimeMillis()): JSONObject {
        require(type in listOf("water", "body", "meal"))
        when(type) {
            "water" -> require(data.getInt("amountMl") in 1..10000)
            "body" -> require(data.getInt("weightGrams") in 1000..500000 && data.getInt("waistMm") in 200..3000)
            "meal" -> require(data.getInt("kcal") in 0..20000 && data.getString("name").length in 1..100)
        }
        val local=Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault())
        val id=UUID.randomUUID().toString()
        val envelope=JSONObject().put("version",1).put("kind","daily").put("entry",JSONObject()
            .put("id",id).put("originDeviceId",PulseStore.device(context)).put("type",type)
            .put("performedOn",local.toLocalDate().toString()).put("minuteOfDay",local.hour*60+local.minute)
            .put("recordedAtMs",now).put("data",data))
        val payload=envelope.toString()
        require(payload.toByteArray(Charsets.UTF_8).size<=16000)
        PulseStore.db(context).training().save(TrainingRecord().apply { this.id=id;kind="entry";payloadJson=payload;sha256=TrainingStore.hash(payload);revision=1 })
        TrainingSyncWorker.enqueue(context)
        return envelope
    }
    fun meal(menu: JSONObject, portions: Int): JSONObject {
        require(portions in 500..10000 && portions%500==0)
        fun scale(value:Int)=(value.toLong()*portions+500)/1000
        val component=JSONObject().put("version",1).put("foodId",menu.getString("id"))
            .put("name",menu.getString("name")).put("serving",menu.optString("serving","1 porción del menú"))
            .put("kcalPerServing",menu.getInt("kcal")).put("quantityMilli",portions)
        for(key in listOf("proteinMilliG","carbsMilliG","fatMilliG"))component.put(key,if(menu.isNull(key))JSONObject.NULL else menu.getInt(key))
        return JSONObject().put("name",menu.getString("name")).put("description",menu.optString("description",""))
            .put("kcal",scale(menu.getInt("kcal"))).put("mealType",menu.optString("mealType","Comida"))
            .put("menuId",if(menu.optString("kind")=="food")JSONObject.NULL else menu.getString("id")).put("componentsJson",JSONArray().put(component).toString())
    }
}
