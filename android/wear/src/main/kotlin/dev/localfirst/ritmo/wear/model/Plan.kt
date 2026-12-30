package dev.localfirst.ritmo.wear.model

import java.time.LocalDate
import org.json.JSONArray
import org.json.JSONObject

/** One exercise of a routine, with what to lift already filled in by the phone. */
data class Item(
    val id: String,
    val name: String,
    val muscles: List<String>,
    val sets: Int,
    val reps: Int,
    val lb: Double?,
    val seconds: Int?,
    val rest: Int,
) {
    /** It is done for a time, not for repetitions. */
    val timed
        get() = seconds != null

    fun json(): JSONObject =
        JSONObject()
            .put("id", id)
            .put("name", name)
            .put("muscles", JSONArray(muscles))
            .put("sets", sets)
            .put("reps", reps)
            .put("lb", lb)
            .put("seconds", seconds)
            .put("rest", rest)

    companion object {
        fun of(o: JSONObject) =
            Item(
                id = o.getString("id"),
                name = o.getString("name"),
                muscles = o.optJSONArray("muscles").strings(),
                sets = o.optInt("sets", 3),
                reps = o.optInt("reps", 10).coerceAtLeast(1),
                lb = o.optDouble("lb").takeIf { it.isFinite() },
                seconds = o.optInt("seconds").takeIf { it > 0 },
                rest = o.optInt("rest", 90),
            )
    }
}

data class Routine(
    val id: String,
    val name: String,
    val items: List<Item>,
    /** Monday is 0. */
    val days: List<Int> = emptyList(),
) {
    companion object {
        fun of(o: JSONObject) =
            Routine(
                id = o.getString("id"),
                name = o.getString("name"),
                items = o.optJSONArray("items").objects().map(Item::of),
                days = o.optJSONArray("days").ints(),
            )
    }
}

private const val BRAND = 0x7446C7L

/** What the phone sends: the gym, its color and the routines. */
data class Plan(
    val name: String = "Ritmo",
    val color: Long = OPAQUE or BRAND,
    val signedIn: Boolean = false,
    val today: String? = null,
    val routines: List<Routine> = emptyList(),
) {
    /**
     * The one for that day or the next one coming, as the phone chooses it: it may have been days
     * since it sent this. Without fixed days, the one that the phone said.
     */
    fun next(day: LocalDate): Routine? =
        (0..6).firstNotNullOfOrNull { i ->
            routines.firstOrNull { (day.dayOfWeek.value - 1 + i) % 7 in it.days }
        } ?: routines.firstOrNull { it.id == today } ?: routines.firstOrNull()

    companion object {
        private const val OPAQUE = 0xFF000000

        fun of(text: String): Plan {
            val o = JSONObject(text)
            val color = o.optString("color").removePrefix("#").toLongOrNull(16)
            return Plan(
                name = o.optString("name", "Ritmo"),
                color = OPAQUE or (color?.takeIf { it <= 0xFFFFFF } ?: BRAND),
                signedIn = o.optBoolean("signed_in"),
                today = o.text("today"),
                routines =
                    o.optJSONArray("routines").objects().map(Routine::of).filter {
                        it.items.isNotEmpty()
                    },
            )
        }
    }
}
