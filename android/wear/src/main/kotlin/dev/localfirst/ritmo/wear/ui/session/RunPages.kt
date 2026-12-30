package dev.localfirst.ritmo.wear.ui.session

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.Text
import java.util.Locale
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.clock
import dev.localfirst.ritmo.wear.ui.components.TwoPages
import dev.localfirst.ritmo.wear.ui.components.now
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** The distance and, to the left, the actions. */
@Composable
fun RunPages(active: Active) {
    BackHandler {}
    TwoPages { page, front -> if (page == 1) ActionsScreen(active, front) else Running(active) }
}

@Composable
private fun Running(active: Active) {
    val seconds = active.seconds(now())
    val km = active.meters / 1000
    Column(
        Modifier.fillMaxSize().background(Color.Black),
        Arrangement.Center,
        Alignment.CenterHorizontally,
    ) {
        Text(
            if (active.pausedAt != null) "En pausa" else "Kilómetros",
            color = Muted,
            fontSize = 14.sp,
        )
        Text(
            "%.2f".format(Locale.US, km),
            fontSize = 56.sp,
            lineHeight = 58.sp,
            fontWeight = FontWeight.Bold,
        )
        Text(clock(seconds), fontSize = 26.sp, fontWeight = FontWeight.SemiBold)
        Spacer(Modifier.height(6.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            val pace = if (km < .05) "Sin ritmo" else "${clock((seconds / km).toInt())} /km"
            Text(pace, color = Muted, fontSize = 16.sp)
            Gym.bpm?.let {
                Text(
                    "$it lpm",
                    color = MaterialTheme.colorScheme.secondary,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.SemiBold,
                )
            }
        }
    }
}
