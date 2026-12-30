package dev.localfirst.ritmo.wear.ui.session

import androidx.compose.foundation.layout.Column
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.Text
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.clock
import dev.localfirst.ritmo.wear.model.plural
import dev.localfirst.ritmo.wear.ui.components.Choice
import dev.localfirst.ritmo.wear.ui.components.Scrolling
import dev.localfirst.ritmo.wear.ui.components.now
import dev.localfirst.ritmo.wear.ui.theme.Danger
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** Pause, finish and, in a routine, go to another exercise. */
@Composable
fun ActionsScreen(active: Active, front: Boolean) {
    // Finishing takes two taps; leaving the page forgets the first one.
    var sure by remember(front) { mutableStateOf(false) }
    val chosen = MaterialTheme.colorScheme.secondary
    Scrolling {
        item { ListHeader { Progress(active) } }
        item {
            Choice(if (active.pausedAt == null) "Pausar" else "Seguir") {
                val now = System.currentTimeMillis()
                Gym.change { if (it.pausedAt == null) it.pause(now) else it.resume(now) }
            }
        }
        item {
            if (sure) Choice("Toca otra vez para terminar", color = Danger) { Gym.finish() }
            else Choice("Terminar") { sure = true }
        }
        if (active.items.size > 1) {
            item { ListHeader { Text("Cambiar de ejercicio", color = Muted) } }
            items(active.items.size) { place ->
                val item = active.items[place]
                Choice(
                    item.name,
                    "${active.doneAt(place).size} de ${item.sets}",
                    if (place == active.index) chosen else Color.White,
                ) {
                    Gym.change { it.goTo(place) }
                }
            }
        }
    }
}

@Composable
private fun Progress(active: Active) =
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(
            clock(active.seconds(now())),
            fontSize = 24.sp,
            fontWeight = FontWeight.Bold,
            color = Color.White,
        )
        val sets = if (active.run) null else plural(active.done.size, "serie", "series")
        Text(
            listOfNotNull(sets, Gym.bpm?.let { "$it lpm" }).joinToString(", "),
            fontSize = 14.sp,
            color = Muted,
        )
    }
