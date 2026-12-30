package dev.localfirst.ritmo.wear.ui.components

import androidx.compose.foundation.focusable
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.rotary.onRotaryScrollEvent
import androidx.compose.ui.platform.LocalHapticFeedback
import kotlin.math.abs

/** A bezel or a crown with clicks sends one big jump per click; a smooth one, many small ones. */
private const val CLICK = 48f

/** How far a finger goes for each step. */
private const val DRAG = 26f

/**
 * Turns the bezel, the crown or a finger going up and down into whole steps, with a tick for each
 * one.
 */
@Composable
fun Modifier.dial(on: Boolean, change: (Int) -> Unit): Modifier {
    val focus = remember { FocusRequester() }
    val haptic = LocalHapticFeedback.current
    var turned by remember { mutableFloatStateOf(0f) }
    fun step(n: Int) {
        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
        change(n)
    }
    fun turn(pixels: Float, each: Float) {
        turned += pixels
        val steps = (turned / each).toInt()
        if (steps == 0) return
        turned -= steps * each
        step(steps)
    }
    LaunchedEffect(on) { if (on) focus.requestFocus() }
    return onRotaryScrollEvent {
            val pixels = it.verticalScrollPixels
            if (abs(pixels) >= CLICK) {
                turned = 0f
                step(if (pixels > 0) 1 else -1)
            } else turn(pixels, CLICK)
            true
        }
        .focusRequester(focus)
        .focusable()
        .draggable(rememberDraggableState { turn(-it, DRAG) }, Orientation.Vertical)
}
