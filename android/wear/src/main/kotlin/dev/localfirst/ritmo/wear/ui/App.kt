package dev.localfirst.ritmo.wear.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.wear.compose.material3.AppScaffold
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.ui.home.HomeScreen
import dev.localfirst.ritmo.wear.ui.session.RunPages
import dev.localfirst.ritmo.wear.ui.session.SessionPages
import dev.localfirst.ritmo.wear.ui.session.SummaryScreen
import dev.localfirst.ritmo.wear.ui.theme.WatchTheme

/** One thing at a time: what is going on, how it ended, or what to train. */
@Composable
fun App() = WatchTheme {
    AppScaffold {
        val active = Gym.active
        val ended = Gym.finished
        when {
            active != null && active.run -> RunPages(active)
            active != null -> SessionPages(active)
            ended != null -> SummaryScreen(ended)
            else -> HomeScreen()
        }
    }
}
