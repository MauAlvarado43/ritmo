package dev.localfirst.ritmo.wear

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material.Text

internal val pauseInk = Color(0xFFFFCF7A)
internal val finishInk = Color(0xFFFFB4A7)
internal enum class WatchSymbol { Pause, Play, Stop, Check, Minus, Plus }

/** Small vector glyphs, independent of fonts and with no extra icon dependency. */
@Composable internal fun WatchGlyph(symbol: WatchSymbol, color: Color, modifier: Modifier = Modifier.size(20.dp)) {
    Canvas(modifier) {
        val w = size.width; val h = size.height; val stroke = 2.5.dp.toPx()
        fun line(x1: Float, y1: Float, x2: Float, y2: Float) = drawLine(color, Offset(w*x1,h*y1), Offset(w*x2,h*y2), stroke, StrokeCap.Round)
        when (symbol) {
            WatchSymbol.Pause -> { line(.35f,.25f,.35f,.75f); line(.65f,.25f,.65f,.75f) }
            WatchSymbol.Stop -> drawRoundRect(color,Offset(w*.25f,h*.25f), Size(w*.5f,h*.5f), androidx.compose.ui.geometry.CornerRadius(2.dp.toPx()))
            WatchSymbol.Play -> {
                val path = androidx.compose.ui.graphics.Path().apply { moveTo(w*.3f,h*.2f); lineTo(w*.78f,h*.5f); lineTo(w*.3f,h*.8f); close() }
                drawPath(path,color)
            }
            WatchSymbol.Check -> { line(.2f,.5f,.42f,.72f); line(.42f,.72f,.82f,.28f) }
            WatchSymbol.Minus -> line(.25f,.5f,.75f,.5f)
            WatchSymbol.Plus -> { line(.25f,.5f,.75f,.5f); line(.5f,.25f,.5f,.75f) }
        }
    }
}

/** A 48 dp touch target around a lighter, smaller step control. */
@Composable internal fun WatchRepStep(add: Boolean, busy: Boolean, click: () -> Unit) {
    Box(Modifier.size(48.dp).clickable(enabled=!busy,onClick=click)
        .semantics { contentDescription=if(add) "Una repetición más" else "Una repetición menos" }, contentAlignment=Alignment.Center) {
        Box(Modifier.size(36.dp).border(1.dp,Color(0xFF655377),RoundedCornerShape(12.dp)),contentAlignment=Alignment.Center) {
            WatchGlyph(if(add) WatchSymbol.Plus else WatchSymbol.Minus,Color(0xFFDEC7FF))
        }
    }
}

/** Icon and label stay inside the bottom chord of a round screen. */
@Composable internal fun WatchSessionControls(running: Boolean, busy: Boolean, pause: () -> Unit, finish: () -> Unit) {
    Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.spacedBy(12.dp,Alignment.CenterHorizontally),verticalAlignment=Alignment.CenterVertically) {
        WatchControlButton(if(running) "Pausar" else "Reanudar", if(running) WatchSymbol.Pause else WatchSymbol.Play, pauseInk, Color(0xFF3B3022), busy, pause)
        WatchControlButton("Finalizar", WatchSymbol.Stop, finishInk, Color(0xFF422928), busy, finish)
    }
}

@Composable private fun WatchControlButton(label:String,symbol:WatchSymbol,ink:Color,bg:Color,busy:Boolean,click:()->Unit) {
    val density=LocalDensity.current
    val measurer=rememberTextMeasurer()
    // Fit the whole word inside its target when the user enlarges system text.
    val labelSize=remember(label,density.density,density.fontScale,measurer) {
        val available=with(density){46.dp.roundToPx()}
        (20 downTo 12).map {(it/2f).sp}.firstOrNull {
            measurer.measure(AnnotatedString(label),TextStyle(fontSize=it),softWrap=false,maxLines=1).size.width<=available
        } ?: 6.sp
    }
    Column(Modifier.width(48.dp).heightIn(min=48.dp).clickable(enabled=!busy,onClick=click)
        .semantics { contentDescription=label },horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center) {
        Box(Modifier.width(32.dp).height(27.dp).background(bg,RoundedCornerShape(9.dp)),contentAlignment=Alignment.Center) { WatchGlyph(symbol,if(busy) Color.Gray else ink) }
        Spacer(Modifier.height(3.dp))
        Text(label,fontSize=labelSize,lineHeight=labelSize*1.2f,color=if(busy) Color.Gray else ink,textAlign=TextAlign.Center,maxLines=1,softWrap=false)
    }
}
