package dev.localfirst.ritmo.wear.ui.session

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.clock
import dev.localfirst.ritmo.wear.ui.components.KeepOn
import dev.localfirst.ritmo.wear.ui.components.Message
import dev.localfirst.ritmo.wear.ui.components.TwoPages

/** The set or the rest and, to the left, the rest of the actions. */
@Composable
fun SessionPages(active: Active) {
    KeepOn(active.pausedAt == null)
    // Going back does not throw anything away.
    BackHandler {}
    TwoPages { page, front ->
        if (page == 1) ActionsScreen(active, front) else Current(active, front)
    }
}

@Composable
private fun Current(active: Active, front: Boolean) {
    val item = active.item
    when {
        active.pausedAt != null ->
            Message("En pausa", "Seguir", clock(active.seconds(System.currentTimeMillis()))) {
                Gym.change { it.resume(System.currentTimeMillis()) }
            }
        item == null -> Message("Sin ejercicios", "Terminar") { Gym.finish() }
        active.complete -> Message("Rutina completa", "Terminar") { Gym.finish() }
        active.restUntil != null -> RestScreen(active, active.restUntil)
        else -> SetScreen(active, item, front)
    }
}
