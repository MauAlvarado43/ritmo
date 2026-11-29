package dev.localfirst.ritmo.wear

import org.json.*
import org.junit.Assert.*
import org.junit.Test
import java.util.UUID

class TrainingSessionTest {
    private val now=1791936000000L
    private fun routine()=JSONObject().put("id",UUID.randomUUID().toString()).put("name","Pecho + espalda")
        .put("exercises",JSONArray().put(JSONObject().put("name","Press").put("muscleGroup","Pecho")
            .put("targetSets",3).put("targetReps",10).put("defaultMilliLb",45000)))
    @Test fun `routine targets are not performed sets`() {
        val s=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now).getJSONObject("session")
        assertEquals(0,s.getJSONArray("exercises").getJSONObject(0).getJSONArray("sets").length())
        assertEquals(1,s.getInt("revision"))
        assertEquals(5000L,TrainingSession.elapsed(s,now+5000))
    }
    @Test fun `pause and restart survive json reload`() {
        val s=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now).getJSONObject("session")
        TrainingSession.toggle(s,now+10000)
        val reload=JSONObject(s.toString())
        assertEquals(10000L,TrainingSession.elapsed(reload,now+50000))
        TrainingSession.toggle(reload,now+60000)
        assertEquals(20000L,TrainingSession.elapsed(reload,now+70000))
        assertEquals(0L,TrainingSession.elapsed(TrainingSession.newSession(null,UUID.randomUUID().toString(),now).getJSONObject("session"),now-1000))
    }
    @Test fun `real sets keep ids and exact units through finish`() {
        val envelope=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now)
        val s=envelope.getJSONObject("session");val exercise=s.getJSONArray("exercises").getJSONObject(0)
        TrainingSession.addSet(s,exercise.getString("id"),8,45000,now+10000)
        val id=exercise.getJSONArray("sets").getJSONObject(0).getString("id")
        assertEquals(20412,exercise.getJSONArray("sets").getJSONObject(0).getInt("weightGrams"))
        TrainingSession.finish(envelope,now+15000)
        TrainingSession.finish(envelope,now+16000)
        assertEquals(3,s.getInt("revision"))
        assertEquals(id,s.getJSONArray("exercises").getJSONObject(0).getJSONArray("sets").getJSONObject(0).getString("id"))
        assertEquals(15000L,s.getLong("elapsedMs"))
    }
    @Test fun `running duration is stored without inventing distance`() {
        val envelope=TrainingSession.newSession(null,UUID.randomUUID().toString(),now)
        TrainingSession.finish(envelope,now+60000)
        val s=envelope.getJSONObject("session")
        assertEquals(60000L,s.getLong("elapsedMs"));assertEquals(0L,s.getLong("distanceMm"))
    }
    @Test(expected=IllegalArgumentException::class) fun `cannot finish empty strength workout`() {
        TrainingSession.finish(TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now),now+1000)
    }
    @Test(expected=IllegalArgumentException::class) fun `invalid reps never mutate sets`() {
        val s=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now).getJSONObject("session")
        TrainingSession.addSet(s,s.getJSONArray("exercises").getJSONObject(0).getString("id"),0,45000,now+1000)
    }
    @Test fun `selection and rest retain default values without recording fake sets`() {
        val s=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now).getJSONObject("session")
        val e=s.getJSONArray("exercises").getJSONObject(0)
        TrainingSession.choose(s,e.getString("id"),now+1000)
        assertEquals("record",s.getString("uiPhase"))
        assertEquals(45000,e.getInt("lastMilliLb"))
        assertEquals(0,e.getJSONArray("sets").length())
        TrainingSession.addSet(s,e.getString("id"),12,47000,now+2000)
        assertEquals("rest",s.getString("uiPhase"))
        TrainingSession.choose(s,null,now+3000)
        assertEquals("pick",s.getString("uiPhase"))
        assertEquals(now+3000,s.getJSONArray("exerciseWindows").getJSONObject(0).getLong("endMs"))
        TrainingSession.choose(s,e.getString("id"),now+4000)
        assertEquals(12,e.getInt("lastReps"));assertEquals(47000,e.getInt("lastMilliLb"))
    }
    @Test fun `handoff advances one ownership generation and checkpoints timer`() {
        val s=TrainingSession.newSession(routine(),UUID.randomUUID().toString(),now).getJSONObject("session")
        val phone=UUID.randomUUID().toString()
        TrainingSession.yieldToPhone(s,now+5000,phone)
        assertEquals("phone",s.getString("owner"));assertEquals(1,s.getInt("ownerGeneration"))
        assertEquals(phone,s.getString("writerDeviceId"))
        assertEquals(5000L,s.getLong("elapsedMs"));assertEquals(6000L,TrainingSession.elapsed(s,now+6000))
    }

}
