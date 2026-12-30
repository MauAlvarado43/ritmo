package dev.localfirst.ritmo.wear.ui.home

import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.foundation.lazy.items
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.Text
import java.time.Instant
import java.time.ZoneId
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Plan
import dev.localfirst.ritmo.wear.model.Routine
import dev.localfirst.ritmo.wear.model.plural
import dev.localfirst.ritmo.wear.ui.components.Choice
import dev.localfirst.ritmo.wear.ui.components.Scrolling
import dev.localfirst.ritmo.wear.ui.components.Stage
import dev.localfirst.ritmo.wear.ui.components.TwoPages
import dev.localfirst.ritmo.wear.ui.components.now
import dev.localfirst.ritmo.wear.ui.components.withPermissions
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** Today's routine and one button. The other routines, running and water are to the left. */
@Composable
fun HomeScreen() {
    val plan = Gym.plan
    // Read again every minute: at midnight it is the turn of another one.
    val today = Instant.ofEpochMilli(now(60_000)).atZone(ZoneId.systemDefault()).toLocalDate()
    val next = plan.next(today)
    val go = withPermissions()
    TwoPages(second = plan.signedIn) { page, _ ->
        if (page == 0) Next(plan, next) { go { if (next != null) Gym.start(next) else Gym.run() } }
        else Others(plan.routines.filter { it.id != next?.id }, go)
    }
}

@Composable
private fun Next(plan: Plan, next: Routine?, onStart: () -> Unit) {
    val (title, detail) =
        when {
            next != null -> next.name to plural(next.items.size, "ejercicio", "ejercicios")
            plan.signedIn -> "Sin rutina" to "Crea una en tu celular"
            else -> "Entra en tu celular" to "Tus rutinas llegan solas"
        }
    Stage(if (next != null) "Empezar" else "Correr", onStart) {
        Text(
            plan.name,
            color = Muted,
            fontSize = 14.sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            title,
            Modifier.padding(horizontal = 22.dp, vertical = 2.dp),
            fontSize = 28.sp,
            lineHeight = 29.sp,
            fontWeight = FontWeight.Bold,
            textAlign = TextAlign.Center,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
        )
        Text(detail, color = Muted, fontSize = 15.sp, textAlign = TextAlign.Center)
    }
}

@Composable
private fun Others(routines: List<Routine>, go: (() -> Unit) -> Unit) {
    val haptic = LocalHapticFeedback.current
    var glasses by rememberSaveable { mutableStateOf(0) }
    Scrolling {
        item { ListHeader { Text("Otra cosa", color = Muted) } }
        item { Choice("Correr", "Distancia y pulso") { go { Gym.run() } } }
        item {
            Choice("Tomé 250 ml", if (glasses == 0) "Agua" else "${glasses * 250} ml anotados") {
                Gym.water(250)
                glasses++
                haptic.performHapticFeedback(HapticFeedbackType.LongPress)
            }
        }
        items(routines) { routine ->
            Choice(routine.name, plural(routine.items.size, "ejercicio", "ejercicios")) {
                go { Gym.start(routine) }
            }
        }
    }
}
