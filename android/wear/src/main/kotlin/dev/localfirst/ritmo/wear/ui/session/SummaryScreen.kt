package dev.localfirst.ritmo.wear.ui.session

import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.Text
import java.util.Locale
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.model.Active
import dev.localfirst.ritmo.wear.model.clock
import dev.localfirst.ritmo.wear.ui.components.Stage
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** How it ended. */
@Composable
fun SummaryScreen(ended: Active) =
    Stage("Listo", { Gym.finished = null }) {
        Text(
            ended.name,
            Modifier.padding(horizontal = 24.dp, vertical = 4.dp),
            color = MaterialTheme.colorScheme.secondary,
            fontSize = 17.sp,
            fontWeight = FontWeight.SemiBold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        for ((value, unit) in facts(ended)) {
            Row(verticalAlignment = Alignment.Bottom) {
                Text(value, fontSize = 23.sp, lineHeight = 26.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.width(6.dp))
                Text(unit, Modifier.padding(bottom = 2.dp), color = Muted, fontSize = 15.sp)
            }
        }
    }

private fun facts(ended: Active): List<Pair<String, String>> {
    val pounds = ended.done.sumOf { (it.lb ?: 0.0) * (it.reps ?: 0) }.toInt()
    return listOfNotNull(
        clock(ended.seconds(ended.pausedAt ?: ended.started)) to "de tiempo",
        if (ended.run) "%.2f".format(Locale.US, ended.meters / 1000) to "km"
        else "${ended.done.size}" to if (ended.done.size == 1) "serie" else "series",
        if (pounds > 0) "%,d".format(Locale.US, pounds) to "lb en total" else null,
        ended.averageBpm?.let { "$it" to "lpm" },
    )
}
