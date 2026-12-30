package dev.localfirst.ritmo.wear.ui.components

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext

/** The sensor's permission changed its name in Android 16. */
val HEART_RATE =
    if (Build.VERSION.SDK_INT >= 36) "android.permission.health.READ_HEART_RATE"
    else Manifest.permission.BODY_SENSORS

private val WANTED =
    listOfNotNull(
        HEART_RATE,
        Manifest.permission.ACTIVITY_RECOGNITION,
        Manifest.permission.ACCESS_FINE_LOCATION,
        if (Build.VERSION.SDK_INT >= 33) Manifest.permission.POST_NOTIFICATIONS else null,
    )

/**
 * Asks for what training uses, once, and goes on. Whoever says no trains just the same, without
 * heart rate.
 */
@Composable
fun withPermissions(): (() -> Unit) -> Unit {
    var next by remember { mutableStateOf({}) }
    val ask =
        rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
            next()
        }
    val context = LocalContext.current
    return { go ->
        val prefs = context.getSharedPreferences("asked", 0)
        val missing =
            WANTED.filter { context.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
        if (missing.isEmpty() || prefs.getBoolean("done", false)) go()
        else {
            next = go
            prefs.edit().putBoolean("done", true).apply()
            ask.launch(missing.toTypedArray())
        }
    }
}
