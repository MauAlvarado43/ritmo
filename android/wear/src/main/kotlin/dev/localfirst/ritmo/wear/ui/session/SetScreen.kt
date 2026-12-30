package dev.localfirst.ritmo.wear.ui.session

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.Text
import kotlinx.coroutines.delay
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.Item
import dev.localfirst.ritmo.wear.model.nextWeight
import dev.localfirst.ritmo.wear.model.short
import dev.localfirst.ritmo.wear.ui.components.BigNumber
import dev.localfirst.ritmo.wear.ui.components.Stage
import dev.localfirst.ritmo.wear.ui.components.dial
import dev.localfirst.ritmo.wear.ui.components.now
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** The set to do now. The bezel changes its numbers and the button saves it. */
@Composable
fun SetScreen(active: Active, item: Item, front: Boolean) {
    val number = active.doneAt(active.index).size + 1
    // Which number the bezel moves. It stays from one set to the next.
    val weight = rememberSaveable { mutableStateOf(false) }
    // Each set starts from its own proposal.
    key(active.index, number) {
        if (item.seconds != null) TimedSet(item, item.seconds, number, front)
        else WeightSet(item, active.proposal(), number, front, weight)
    }
}

@Composable
private fun WeightSet(
    item: Item,
    proposal: Pair<Int, Double?>,
    number: Int,
    front: Boolean,
    chosen: MutableState<Boolean>,
) {
    var weight by chosen
    var reps by rememberSaveable { mutableIntStateOf(proposal.first) }
    var lb by rememberSaveable { mutableDoubleStateOf(proposal.second ?: 0.0) }
    val haptic = LocalHapticFeedback.current
    val dial =
        Modifier.dial(front) { n ->
            if (weight) lb = nextWeight(lb, n) else reps = (reps + n).coerceIn(1, 200)
        }
    Stage(
        "Listo",
        {
            haptic.performHapticFeedback(HapticFeedbackType.LongPress)
            Gym.change { it.save(reps, lb, null, System.currentTimeMillis()) }
        },
        dial,
    ) {
        Title(item, number)
        Row(
            horizontalArrangement = Arrangement.spacedBy(26.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            BigNumber(reps.toString(), "reps", !weight) { weight = false }
            BigNumber(lb.short(), "lb", weight) { weight = true }
        }
    }
}

@Composable
private fun TimedSet(item: Item, planned: Int, number: Int, front: Boolean) {
    var seconds by rememberSaveable { mutableIntStateOf(planned) }
    var until by rememberSaveable { mutableStateOf<Long?>(null) }
    val haptic = LocalHapticFeedback.current
    fun save(did: Int) = Gym.change { it.save(0, null, did, System.currentTimeMillis()) }
    LaunchedEffect(until) {
        val end = until ?: return@LaunchedEffect
        delay(end - System.currentTimeMillis())
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
        save(seconds)
    }
    Stage(
        if (until == null) "Empezar" else "Listo",
        {
            haptic.performHapticFeedback(HapticFeedbackType.LongPress)
            val at = System.currentTimeMillis()
            val end = until
            if (end == null) until = at + seconds * 1000L
            else {
                until = null
                save((seconds - ((end - at) / 1000).toInt()).coerceIn(1, seconds))
            }
        },
        Modifier.dial(front && until == null) { n -> seconds = (seconds + n * 5).coerceIn(5, 3600) },
    ) {
        Title(item, number)
        val left = until?.let { ((it - now(250)) / 1000f).toInt() + 1 }
        BigNumber((left ?: seconds).toString(), "segundos", true)
    }
}

@Composable
private fun Title(item: Item, number: Int) {
    Text(
        item.name,
        Modifier.padding(horizontal = 26.dp),
        fontSize = 16.sp,
        lineHeight = 17.sp,
        fontWeight = FontWeight.SemiBold,
        textAlign = TextAlign.Center,
        maxLines = 2,
        overflow = TextOverflow.Ellipsis,
    )
    Text(
        if (number > item.sets) "Serie extra" else "Serie $number de ${item.sets}",
        color = Muted,
        fontSize = 14.sp,
        lineHeight = 16.sp,
    )
}
