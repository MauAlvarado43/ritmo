package dev.localfirst.ritmo.wear.ui.theme

import androidx.compose.foundation.background
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.luminance
import androidx.wear.compose.material3.ColorScheme
import androidx.wear.compose.material3.MaterialTheme
import dev.localfirst.ritmo.wear.data.Gym

val Muted = Color(0xFFA9ADB2)
val Danger = Color(0xFFFF8A88)

/** Black, with the gym's color on the buttons and on what is chosen. */
@Composable
fun WatchTheme(content: @Composable () -> Unit) {
    val brand = Color(Gym.plan.color)
    val fill = if (contrast(brand, Color.Black) < 1.6f) readable(brand) else brand
    val on = if (contrast(Color.White, fill) >= 4.5f) Color.White else Color.Black
    MaterialTheme(
        ColorScheme(
            primary = fill,
            onPrimary = on,
            primaryContainer = fill,
            onPrimaryContainer = on,
            primaryDim = fill,
            secondary = readable(brand),
            background = Color.Black,
            onBackground = Color.White,
            surfaceContainer = Color(0xFF222427),
            onSurface = Color.White,
            onSurfaceVariant = Muted,
        ),
        content = content,
    )
}

private fun contrast(a: Color, b: Color): Float {
    val x = a.luminance()
    val y = b.luminance()
    return (maxOf(x, y) + .05f) / (minOf(x, y) + .05f)
}

/** The gym's color, lightened as little as possible until it reads on black. */
private fun readable(c: Color): Color =
    generateSequence(0f) { it + .04f }
        .takeWhile { it <= 1f }
        .map { lerp(c, Color.White, it) }
        .firstOrNull { contrast(it, Color.Black) >= 4.8f } ?: Color.White
