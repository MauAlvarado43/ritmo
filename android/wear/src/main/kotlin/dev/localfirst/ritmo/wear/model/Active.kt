package dev.localfirst.ritmo.wear.model

import java.util.UUID
import dev.localfirst.ritmo.wear.ui.components.now

data class DoneSet(
    val id: String,
    val item: Item,
    val reps: Int?,
    val lb: Double?,
    val seconds: Int?,
    val at: Long,
    /** Its place in the routine: the same exercise may be in it twice. */
    val place: Int,
)

/** A session or a run going on. It never changes: each thing that happens gives a new one. */
data class Active(
    val id: String = UUID.randomUUID().toString(),
    val run: Boolean = false,
    val routine: String? = null,
    val name: String,
    val items: List<Item> = emptyList(),
    val started: Long,
    val index: Int = 0,
    val done: List<DoneSet> = emptyList(),
    val restUntil: Long? = null,
    val pausedAt: Long? = null,
    /** Milliseconds of the pauses that already ended. */
    val paused: Long = 0,
    /** The second and the beats per minute of each reading. */
    val hr: List<Pair<Int, Int>> = emptyList(),
    val meters: Double = 0.0,
    /** What the sensor said the last time, which also counts what was walked in the pauses. */
    val measured: Double = 0.0,
) {
    val item: Item?
        get() = items.getOrNull(index)

    val complete
        get() = items.isNotEmpty() && items.indices.none(::isMissing)

    val averageBpm: Int?
        get() = hr.takeIf { it.isNotEmpty() }?.map { it.second }?.average()?.toInt()

    fun doneAt(place: Int) = done.filter { it.place == place }

    private fun isMissing(place: Int) = doneAt(place).size < items[place].sets

    fun seconds(now: Long) =
        (((pausedAt ?: now) - started - paused) / 1000).toInt().coerceAtLeast(0)

    /**
     * What to propose for the next set: the same as the previous one, or what the phone filled in.
     */
    fun proposal(): Pair<Int, Double?> {
        val i = item!!
        val last = doneAt(index).lastOrNull() ?: return i.reps to i.lb
        return (last.reps ?: i.reps) to last.lb
    }

    /**
     * Saves a set. With the last one of an exercise, the next that is missing comes in while the
     * rest runs.
     */
    fun save(reps: Int, lb: Double?, seconds: Int?, now: Long): Active {
        val i = item ?: return this
        val set =
            DoneSet(
                id = UUID.randomUUID().toString(),
                item = i,
                reps = reps.takeUnless { i.timed },
                lb = lb?.takeIf { it > 0 && !i.timed },
                seconds = seconds.takeIf { i.timed },
                at = now,
                place = index,
            )
        val next = copy(done = done + set)
        val rests = !next.complete && i.rest > 0
        return next.copy(
            index = next.nextIndex(),
            restUntil = if (rests) now + i.rest * 1000L else null,
        )
    }

    /**
     * The same exercise while it has sets left; then the next one that does, going back to those
     * skipped.
     */
    private fun nextIndex(): Int {
        val order = listOf(index) + items.indices.drop(index + 1) + items.indices
        return order.firstOrNull { isMissing(it) } ?: index
    }

    /** Goes to another exercise, without waiting for the rest. */
    fun goTo(place: Int) = copy(index = place, restUntil = null)

    fun skipRest() = copy(restUntil = null)

    fun pause(now: Long) = if (pausedAt != null) this else copy(pausedAt = now, restUntil = null)

    fun resume(now: Long) =
        if (pausedAt == null) this else copy(paused = paused + now - pausedAt, pausedAt = null)

    /**
     * The total that the sensor has measured. What is walked in a pause does not count, and if the
     * sensor starts over what there was stays.
     */
    fun distance(total: Double): Active {
        val more = if (total < measured) total else total - measured
        return copy(measured = total, meters = if (pausedAt == null) meters + more else meters)
    }

    /** One reading every five seconds says the same and weighs little on the way to the phone. */
    fun beat(bpm: Int, now: Long): Active {
        val second = seconds(now)
        val soon = (hr.lastOrNull()?.first ?: -5) > second - 5
        return if (pausedAt != null || soon || bpm !in 25..250) this
        else copy(hr = hr + (second to bpm))
    }
}
