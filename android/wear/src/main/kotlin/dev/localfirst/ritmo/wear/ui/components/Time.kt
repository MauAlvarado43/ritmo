package dev.localfirst.ritmo.wear.ui.components

import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import kotlinx.coroutines.delay

/** A clock that ticks while the screen is seen. */
@Composable
fun now(every: Long = 1000): Long {
    var t by remember { mutableLongStateOf(System.currentTimeMillis()) }
    LaunchedEffect(every) {
        while (true) {
            t = System.currentTimeMillis()
            delay(every - t % every)
        }
    }
    return t
}

/** Does not let the screen turn off. */
@Composable
fun KeepOn(on: Boolean) {
    val window = (LocalContext.current as? ComponentActivity)?.window ?: return
    LaunchedEffect(on) {
        if (on) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }
}
