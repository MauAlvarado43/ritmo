package dev.localfirst.ritmo.wear.model

import org.json.JSONArray
import org.json.JSONObject

/** How a session is kept on disk. It is written with each change, so a restart does not lose it. */
fun Active.toJson(): JSONObject =
    JSONObject()
        .put("id", id)
        .put("run", run)
        .put("routine", routine)
        .put("name", name)
        .put("items", JSONArray(items.map { it.json() }))
        .put("started", started)
        .put("index", index)
        .put("done", JSONArray(done.map { it.toJson() }))
        .put("rest", restUntil)
        .put("paused_at", pausedAt)
        .put("paused", paused)
        .put("hr", hr.toJson())
        .put("meters", meters)
        .put("measured", measured)

fun readActive(o: JSONObject): Active {
    val items = o.optJSONArray("items").objects().map(Item::of)
    return Active(
        id = o.getString("id"),
        run = o.optBoolean("run"),
        routine = o.text("routine"),
        name = o.getString("name"),
        items = items,
        started = o.getLong("started"),
        index = o.optInt("index"),
        done = o.optJSONArray("done").objects().map { readSet(it, items) },
        restUntil = o.optLong("rest").takeIf { it > 0 },
        pausedAt = o.optLong("paused_at").takeIf { it > 0 },
        paused = o.optLong("paused"),
        hr = o.optJSONArray("hr").pairs(),
        meters = o.optDouble("meters", 0.0),
        measured = o.optDouble("measured", o.optDouble("meters", 0.0)),
    )
}

private fun DoneSet.toJson() =
    JSONObject()
        .put("id", id)
        .put("item", item.json())
        .put("reps", reps)
        .put("lb", lb)
        .put("seconds", seconds)
        .put("at", at)
        .put("place", place)

private fun readSet(o: JSONObject, items: List<Item>): DoneSet {
    val item = Item.of(o.getJSONObject("item"))
    return DoneSet(
        id = o.getString("id"),
        item = item,
        reps = o.optInt("reps").takeIf { o.has("reps") },
        lb = o.optDouble("lb").takeIf { it.isFinite() },
        seconds = o.optInt("seconds").takeIf { o.has("seconds") },
        at = o.getLong("at"),
        // One written before there were places goes to the first with its exercise.
        place = o.optInt("place", items.indexOfFirst { it.id == item.id }),
    )
}
