package dev.localfirst.ritmo.wear.model

import java.time.Instant
import dev.localfirst.ritmo.wear.ui.components.now
import org.json.JSONArray
import org.json.JSONObject

/**
 * What goes to the phone when a session ends: rows that it keeps as they are, with the same shape
 * it sends to the server (magnesia-api, app/logs/shapes.py).
 */
fun Active.phoneLog(now: Long): JSONObject =
    if (run) changes(runRow(now))
    else changes(workoutRow(now), *done.mapIndexed(::setRow).toTypedArray())

fun waterLog(id: String, ml: Int, day: String): JSONObject =
    changes(row("water", id, JSONObject().put("day", day).put("ml", ml)))

private fun changes(vararg rows: JSONObject) =
    JSONObject().put("v", 1).put("changes", JSONArray(rows.toList()))

private fun row(kind: String, id: String, data: JSONObject) =
    JSONObject().put("kind", kind).put("id", id).put("data", data)

private fun Active.runRow(now: Long) =
    row(
        "runs",
        id,
        JSONObject()
            .put("started_at", iso(started))
            .put("seconds", seconds(now).coerceAtLeast(1))
            .put("meters", Math.round(meters * 10) / 10.0)
            .put("avg_hr", averageBpm.orNull())
            .put("source", "watch")
            .put("route", JSONArray()),
    )

private fun Active.workoutRow(now: Long) =
    row(
        "workouts",
        id,
        JSONObject()
            .put("routine_id", routine.orNull())
            .put("name", name)
            .put("started_at", iso(started))
            .put("ended_at", iso(now))
            .put("seconds", seconds(now))
            .put("source", "watch")
            .put("notes", "")
            .put("avg_hr", averageBpm.orNull())
            .put("max_hr", hr.maxOfOrNull { it.second }.orNull())
            .put("hr", hr.toJson()),
    )

private fun Active.setRow(position: Int, set: DoneSet) =
    row(
        "sets",
        set.id,
        JSONObject()
            .put("workout_id", id)
            .put("exercise_id", set.item.id)
            .put("exercise_name", set.item.name)
            .put("muscles", JSONArray(set.item.muscles))
            .put("position", position)
            .put("reps", set.reps.orNull())
            .put("weight_lb", set.lb.orNull())
            .put("seconds", set.seconds.orNull())
            .put("done_at", iso(set.at)),
    )

private fun iso(ms: Long) = Instant.ofEpochMilli(ms).toString()

/** The server asks for an explicit null where there is no value. */
private fun Any?.orNull(): Any = this ?: JSONObject.NULL
