package dev.localfirst.ritmo.wear.model

import java.time.LocalDate
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ModelTest {
    private val press = Item("a", "Press de banca", listOf("chest"), 2, 10, 90.0, null, 60)
    private val plank = Item("b", "Plancha", listOf("abs"), 1, 10, null, 45, 0)

    private fun session() =
        Active(id = "w", routine = "r", name = "Torso", items = listOf(press, plank), started = 0)

    /** Exactly what magnesia-app sends (lib/devices/devices.dart). */
    private val state =
        """{"v":1,"name":"Hierro Norte","color":"#0C6E6E","today":"r2","signed_in":true,"routines":[
        {"id":"r1","name":"Torso A","days":[0],"items":[{"id":"a","name":"Press","muscles":["chest"],"sets":4,"rest":90,"reps":10,"lb":92.5,"seconds":null}]},
        {"id":"r2","name":"Core","days":[],"items":[{"id":"b","name":"Plancha","muscles":["abs"],"sets":3,"rest":60,"reps":null,"lb":null,"seconds":45}]},
        {"id":"r3","name":"Vacía","days":[],"items":[]}]}"""

    @Test
    fun `reads what the phone sends`() {
        val p = Plan.of(state)
        assertEquals(listOf("Torso A", "Core"), p.routines.map { it.name })
        val monday = LocalDate.of(2026, 12, 28)
        assertEquals("Torso A", p.next(monday)?.name)
        assertEquals(listOf(0), p.routines[0].days)
        assertEquals(0xFF0C6E6E, p.color)
        assertEquals(92.5, p.routines[0].items[0].lb!!, 0.0)
        assertNull(p.routines[1].items[0].lb)
        assertEquals(45, p.routines[1].items[0].seconds)
        assertNull(Plan.of("""{"name":"X","color":"feo","today":null,"routines":[]}""").next(monday))
    }

    @Test
    fun `goes to the next exercise after the last set and ends complete`() {
        var a = session().save(8, 95.0, null, 1000)
        assertEquals(0, a.index)
        assertEquals(61_000L, a.restUntil)
        assertEquals(8 to 95.0, a.proposal())
        a = a.save(9, 95.0, null, 2000)
        assertEquals(1, a.index)
        a = a.save(0, null, 40, 3000)
        assertTrue(a.complete)
        assertNull(a.restUntil)
        assertEquals(40, a.done.last().seconds)
        assertNull(a.done.last().reps)
    }

    @Test
    fun `an exercise that was skipped comes back`() {
        val a = session().copy(index = 1).save(0, null, 45, 1000)
        assertEquals(0, a.index)
    }

    @Test
    fun `the routine changes with the day without hearing from the phone`() {
        val monday = LocalDate.of(2026, 12, 28)
        val upper = Routine("u", "Torso", listOf(press), listOf(0, 3))
        val legs = Routine("l", "Pierna", listOf(plank), listOf(1))
        val p = Plan(today = "u", routines = listOf(upper, legs))
        assertEquals("Torso", p.next(monday)?.name)
        assertEquals("Pierna", p.next(monday.plusDays(1))?.name)
        assertEquals("Torso", p.next(monday.plusDays(2))?.name)
        val free = Plan(today = "l", routines = listOf(upper, legs).map { it.copy(days = emptyList()) })
        assertEquals("Pierna", free.next(monday)?.name)
    }

    @Test
    fun `the same exercise twice in a routine is done twice`() {
        var a = session().copy(items = listOf(press, plank, press))
        a = a.save(8, 95.0, null, 1000).save(8, 95.0, null, 2000).save(0, null, 45, 3000)
        assertEquals(2, a.index)
        assertEquals(0, a.doneAt(2).size)
        assertEquals(a, readActive(JSONObject(a.toJson().toString())))
        a = a.save(8, 95.0, null, 4000).save(8, 95.0, null, 5000)
        assertTrue(a.complete)
    }

    @Test
    fun `what is walked in a pause does not count`() {
        val run = Active(run = true, name = "Carrera", started = 0)
        var a = run.distance(100.0).pause(1000).distance(150.0).resume(2000).distance(250.0)
        assertEquals(200.0, a.meters, 0.0)
        assertEquals(a, readActive(JSONObject(a.toJson().toString())))
        // The sensor starts over.
        a = a.distance(30.0)
        assertEquals(230.0, a.meters, 0.0)
    }

    @Test
    fun `pauses do not count`() {
        val a = session().pause(10_000).resume(40_000)
        assertEquals(20, a.seconds(50_000))
        assertEquals(10, session().pause(10_000).seconds(99_000))
    }

    @Test
    fun `heart rate is thinned and impossible readings are dropped`() {
        var a = session()
        for (s in 0..20) a = a.beat(120 + s, s * 1000L)
        assertEquals(listOf(0, 5, 10, 15, 20), a.hr.map { it.first })
        assertEquals(a, a.beat(0, 60_000))
        assertEquals(a, a.beat(300, 60_000))
    }

    @Test
    fun `comes back the same after a restart`() {
        val a = session().save(8, 95.0, null, 1000).beat(130, 2000).pause(3000)
        assertEquals(a, readActive(JSONObject(a.toJson().toString())))
    }

    @Test
    fun `what goes to the phone has the shape the server takes`() {
        val o =
            JSONObject(
                session()
                    .save(8, 95.0, null, 1000)
                    .save(9, null, null, 2000)
                    .beat(130, 5000)
                    .phoneLog(60_000)
                    .toString()
            )
        val rows = o.getJSONArray("changes").objects()
        assertEquals(listOf("workouts", "sets", "sets"), rows.map { it.getString("kind") })
        val w = rows[0].getJSONObject("data")
        assertEquals("watch", w.getString("source"))
        assertEquals("1970-01-01T00:01:00Z", w.getString("ended_at"))
        assertEquals(130, w.getInt("max_hr"))
        val s = rows[1].getJSONObject("data")
        assertEquals("w", s.getString("workout_id"))
        assertEquals(95.0, s.getDouble("weight_lb"), 0.0)
        assertTrue(rows[2].getJSONObject("data").isNull("weight_lb"))
        assertNotEquals(rows[1].getString("id"), rows[2].getString("id"))
        assertEquals(listOf(0, 1), rows.drop(1).map { it.getJSONObject("data").getInt("position") })
    }

    @Test
    fun `a glass of water`() {
        val c = waterLog("w", 250, "2026-12-24").getJSONArray("changes").getJSONObject(0)
        assertEquals("water", c.getString("kind"))
        assertEquals(250, c.getJSONObject("data").getInt("ml"))
    }

    @Test
    fun `a run`() {
        val d =
            Active(id = "x", run = true, name = "Carrera", started = 0, meters = 1234.56)
                .phoneLog(600_000)
                .getJSONArray("changes")
                .getJSONObject(0)
        assertEquals("runs", d.getString("kind"))
        assertEquals(1234.6, d.getJSONObject("data").getDouble("meters"), 0.0)
        assertEquals(600, d.getJSONObject("data").getInt("seconds"))
    }

    @Test
    fun `the bezel moves the weight in the steps of its plates`() {
        assertEquals(45.0, nextWeight(42.5, 1), 0.0)
        assertEquals(50.0, nextWeight(45.0, 1), 0.0)
        assertEquals(42.5, nextWeight(45.0, -1), 0.0)
        assertEquals(0.0, nextWeight(2.5, -5), 0.0)
    }
}
