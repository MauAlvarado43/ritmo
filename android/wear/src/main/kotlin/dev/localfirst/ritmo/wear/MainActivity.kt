package dev.localfirst.ritmo.wear

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import dev.localfirst.ritmo.wear.data.Gym
import dev.localfirst.ritmo.wear.service.TrainingService
import dev.localfirst.ritmo.wear.ui.App

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Gym.open(this)
        // A session that was going when the watch restarted goes on.
        if (Gym.active != null) TrainingService.start(this)
        setContent { App() }
    }
}
