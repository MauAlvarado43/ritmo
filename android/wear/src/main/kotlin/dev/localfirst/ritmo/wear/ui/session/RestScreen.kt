package dev.localfirst.ritmo.wear.ui.session

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.CircularProgressIndicator
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.Text
import kotlinx.coroutines.delay
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.clock
import dev.localfirst.ritmo.wear.ui.components.Stage
import dev.localfirst.ritmo.wear.ui.components.now
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** What is left of the rest, as a ring around the watch. It buzzes twice when it ends. */
@Composable
fun RestScreen(active: Active, until: Long) {
    val left = (until - now(200)) / 1000f
    val total = (active.done.lastOrNull()?.item?.rest ?: 90).toFloat()
    val haptic = LocalHapticFeedback.current
    LaunchedEffect(until) {
        delay((until - System.currentTimeMillis()).coerceAtLeast(0))
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
        delay(250)
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
        Gym.change { if (it.restUntil == until) it.skipRest() else it }
    }
    Box(Modifier.fillMaxSize().background(Color.Black), Alignment.Center) {
        CircularProgressIndicator(
            progress = { (left / total).coerceIn(0f, 1f) },
            Modifier.fillMaxSize().padding(4.dp),
        )
        Stage("Saltar", { Gym.change { it.skipRest() } }) {
            Text("Descanso", color = Muted, fontSize = 15.sp)
            Text(
                clock((left + .99f).toInt().coerceAtLeast(0)),
                fontSize = 48.sp,
                lineHeight = 48.sp,
                fontWeight = FontWeight.Bold,
            )
            active.item?.let {
                Text(
                    it.name,
                    Modifier.padding(horizontal = 30.dp),
                    color = Muted,
                    fontSize = 14.sp,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            Gym.bpm?.let {
                Text(
                    "$it lpm",
                    color = MaterialTheme.colorScheme.secondary,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold,
                )
            }
        }
    }
}
