package dev.localfirst.ritmo.wear

import android.database.sqlite.SQLiteDatabase
import androidx.room.Room
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.json.*
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import java.util.UUID

@RunWith(AndroidJUnit4::class)
class TrainingPersistenceTest {
    private val context get() = InstrumentationRegistry.getInstrumentation().targetContext
    @Test fun migrationPreservesPendingPulse() {
        val file=java.io.File(context.cacheDir,"room-migration-${UUID.randomUUID()}.sqlite")
        SQLiteDatabase.openOrCreateDatabase(file,null).use { db ->
            db.execSQL("CREATE TABLE heart_samples (id TEXT NOT NULL PRIMARY KEY, payloadJson TEXT NOT NULL, sha256 TEXT NOT NULL, measuredAtMs INTEGER NOT NULL, acknowledged INTEGER NOT NULL)")
            db.execSQL("INSERT INTO heart_samples VALUES ('preserved','payload','hash',1000,0)")
            db.version=1
        }
        val db=Room.databaseBuilder(context,PulseDatabase::class.java,file.absolutePath).addMigrations(PulseStore.MIGRATION_1_2).build()
        try { assertEquals(1,db.samples().pendingCount());assertEquals("preserved",db.samples().pending().single().id);assertTrue(db.training().pending().isEmpty()) }
        finally {db.close();file.delete()}
    }
    @Test fun pendingSessionSurvivesReopenAndOnlyExactAckClearsIt() {
        val file=java.io.File(context.cacheDir,"room-session-${UUID.randomUUID()}.sqlite")
        var db=Room.databaseBuilder(context,PulseDatabase::class.java,file.absolutePath).build()
        val id=UUID.randomUUID().toString()
        try {
            db.runInTransaction {db.training().save(TrainingRecord().apply {this.id=id;kind="session";payloadJson="saved";sha256="hash2";revision=2})}
            db.close();db=Room.databaseBuilder(context,PulseDatabase::class.java,file.absolutePath).build()
            assertEquals(1,db.training().pending().size)
            assertEquals(0,db.training().ack(id,1,"hash2"));assertEquals(0,db.training().ack(id,2,"bad"))
            assertEquals(1,db.training().pending().size);assertEquals(1,db.training().ack(id,2,"hash2"))
            assertTrue(db.training().pending().isEmpty());assertNotNull(db.training().get(id))
        } finally {db.close();file.delete()}
    }
    @Test fun distanceRetainsPhoneSegmentAndRejectsMetricsFromOldWriter() {
        require(PulseStore.simulated())
        context.getSharedPreferences("emulator-qa",android.content.Context.MODE_PRIVATE).edit().putBoolean("disableTransport",true).commit()
        val prior=TrainingStore.active(context)
        if(prior!=null && prior.getJSONObject("session").optString("owner","watch")=="watch")TrainingStore.change(context,prior.getJSONObject("session").getString("id")){TrainingSession.discard(it,System.currentTimeMillis())}
        val envelope=TrainingStore.start(context,null);val s=envelope.getJSONObject("session");val id=s.getString("id")
        DistanceStore.prepare(context,id,false,"$id:0")
        DistanceStore.record(context,id,100.0,"$id:0")
        assertEquals(100000L,TrainingStore.active(context)!!.getJSONObject("session").getLong("distanceMm"))
        TrainingStore.change(context,id){TrainingSession.yieldToPhone(it.getJSONObject("session"),System.currentTimeMillis(),UUID.randomUUID().toString())}
        val grant=JSONObject(PulseStore.db(context).training().get(id).payloadJson)
        val g=grant.getJSONObject("session")
        g.put("owner","watch").put("ownerGeneration",2).put("writerDeviceId",PulseStore.device(context)).put("distanceMm",350000L)
        val catalog=JSONObject().put("version",2).put("routines",JSONArray()).put("activeSession",grant).toString()
        TrainingStore.acceptCatalog(context,catalog,TrainingStore.hash(catalog))
        DistanceStore.prepare(context,id,false,"$id:2")
        DistanceStore.record(context,id,999.0,"$id:0")
        assertEquals(350000L,TrainingStore.active(context)!!.getJSONObject("session").getLong("distanceMm"))
        DistanceStore.record(context,id,5.0,"$id:2")
        assertEquals(355000L,TrainingStore.active(context)!!.getJSONObject("session").getLong("distanceMm"))
        DistanceStore.prepare(context,id,false,"$id:2:replacement")
        DistanceStore.record(context,id,999.0,"$id:2")
        assertEquals(355000L,TrainingStore.active(context)!!.getJSONObject("session").getLong("distanceMm"))
        DistanceStore.record(context,id,2.0,"$id:2:replacement")
        DistanceStore.record(context,id,1.0,"$id:2:replacement")
        assertEquals(357000L,TrainingStore.active(context)!!.getJSONObject("session").getLong("distanceMm"))
        TrainingStore.change(context,id){TrainingSession.discard(it,System.currentTimeMillis())}
    }
    @Test fun seedEmulatorPreviewCatalog() {
        // Fixtures only on a fresh Wear emulator. No physical-device execution.
        require(PulseStore.simulated())
        context.getSharedPreferences("emulator-qa",android.content.Context.MODE_PRIVATE).edit().putBoolean("disableTransport",true).commit()
        val plans=JSONArray().put(JSONObject().put("id",UUID.randomUUID().toString()).put("name","Pecho + espalda")
            .put("exercises",JSONArray().put(JSONObject().put("id",UUID.randomUUID().toString()).put("name","Press de banca").put("muscleGroup","Pecho").put("targetSets",3).put("targetReps",10).put("defaultMilliLb",45000))
                .put(JSONObject().put("id",UUID.randomUUID().toString()).put("name","Remo").put("muscleGroup","Espalda").put("targetSets",3).put("targetReps",12).put("defaultMilliLb",60000))))
        val payload=JSONObject().put("version",2).put("routines",plans).toString()
        TrainingStore.acceptCatalog(context,payload,TrainingStore.hash(payload))
        assertEquals("Pecho + espalda",TrainingStore.catalog(context).single().getString("name"))
        val prior=TrainingStore.active(context)
        if(prior!=null && prior.getJSONObject("session").optString("owner","watch")=="watch")TrainingStore.change(context,prior.getJSONObject("session").getString("id")){TrainingSession.discard(it,System.currentTimeMillis())}
        val envelope=TrainingStore.start(context,plans.getJSONObject(0))
        val id=envelope.getJSONObject("session").getString("id")
        val exercise=envelope.getJSONObject("session").getJSONArray("exercises").getJSONObject(0).getString("id")
        TrainingStore.change(context,id){TrainingSession.choose(it.getJSONObject("session"),exercise,System.currentTimeMillis())}
        val water=DailyEntryStore.save(context,"water",JSONObject().put("amountMl",250))
        val entryId=water.getJSONObject("entry").getString("id")
        val dao=PulseStore.db(context).training()
        val row=dao.get(entryId)
        assertTrue(dao.pending().any {it.id==entryId})
        assertEquals(0,dao.ack(entryId,1,"wrong"))
        assertEquals(1,dao.ack(entryId,1,row.sha256))
        assertNotNull(dao.get(entryId))
    }
}
