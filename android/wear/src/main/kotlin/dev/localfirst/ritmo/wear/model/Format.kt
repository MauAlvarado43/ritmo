package dev.localfirst.ritmo.wear.model

import java.util.Locale
import kotlin.math.abs

/** «92.5», or «90» when there is nothing after the point. */
fun Double.short(): String =
    if (this == Math.rint(this)) toInt().toString() else "%.1f".format(Locale.US, this)

/** «4:05», or «1:04:05» past the hour. */
fun clock(s: Int): String =
    if (s >= 3600) "%d:%02d:%02d".format(s / 3600, s % 3600 / 60, s % 60)
    else "%d:%02d".format(s / 60, s % 60)

fun plural(n: Int, one: String, many: String) = "$n ${if (n == 1) one else many}"

/** The weight after some turns of the bezel. Heavier plates move it in bigger steps. */
fun nextWeight(from: Double, turns: Int): Double {
    var lb = from
    repeat(abs(turns)) { lb = if (turns > 0) lb + step(lb) else lb - step(lb - .1) }
    return lb.coerceIn(0.0, 2000.0)
}

private fun step(lb: Double) = if (lb >= 45) 5.0 else 2.5
