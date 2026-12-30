package dev.localfirst.ritmo.wear.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnScope
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.foundation.pager.HorizontalPager
import androidx.wear.compose.foundation.pager.rememberPagerState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.EdgeButton
import androidx.wear.compose.material3.EdgeButtonSize
import androidx.wear.compose.material3.HorizontalPagerScaffold
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import dev.localfirst.ritmo.wear.ui.theme.Muted

/** A screen that does not scroll: its content and one button that is always at the edge. */
@Composable
fun Stage(
    action: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit,
) =
    Box(Modifier.fillMaxSize()) {
        Column(
            modifier.fillMaxSize().padding(top = 24.dp, bottom = 60.dp),
            Arrangement.Center,
            Alignment.CenterHorizontally,
            content,
        )
        EdgeButton(
            onClick,
            Modifier.align(Alignment.BottomCenter),
            buttonSize = EdgeButtonSize.Small,
        ) {
            Text(action, fontWeight = FontWeight.SemiBold, fontSize = 17.sp)
        }
    }

/** A few words and what to do next. */
@Composable
fun Message(title: String, action: String, detail: String? = null, onClick: () -> Unit) =
    Stage(action, onClick) {
        Text(
            title,
            Modifier.padding(horizontal = 20.dp),
            fontSize = 27.sp,
            lineHeight = 29.sp,
            fontWeight = FontWeight.Bold,
            textAlign = TextAlign.Center,
        )
        if (detail != null) Text(detail, color = Muted, fontSize = 20.sp)
    }

/** The main thing and, to the left, everything else. Each page knows if it is the one in front. */
@Composable
fun TwoPages(second: Boolean = true, page: @Composable (index: Int, front: Boolean) -> Unit) {
    val pages = rememberPagerState { if (second) 2 else 1 }
    HorizontalPagerScaffold(pagerState = pages, pageIndicator = null) {
        HorizontalPager(state = pages) { page(it, pages.currentPage == it) }
    }
}

/** A list that the bezel scrolls. */
@Composable
fun Scrolling(content: TransformingLazyColumnScope.() -> Unit) {
    val list = rememberTransformingLazyColumnState()
    ScreenScaffold(scrollState = list) { padding ->
        TransformingLazyColumn(
            state = list,
            contentPadding = padding,
            modifier = Modifier.fillMaxSize(),
            verticalArrangement = Arrangement.spacedBy(6.dp),
            content = content,
        )
    }
}

@Composable
fun Choice(name: String, detail: String? = null, color: Color = Color.White, onClick: () -> Unit) =
    Button(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        colors =
            ButtonDefaults.filledTonalButtonColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainer,
                contentColor = color,
            ),
    ) {
        Column {
            Text(
                name,
                fontSize = 16.sp,
                fontWeight = FontWeight.SemiBold,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
            if (detail != null) Text(detail, fontSize = 14.sp, color = Muted)
        }
    }

/** A number; the chosen one is big and is the one the bezel moves. */
@Composable
fun BigNumber(value: String, unit: String, on: Boolean, choose: () -> Unit = {}) =
    Column(
        Modifier.clickable(remember { MutableInteractionSource() }, null, onClick = choose)
            .padding(horizontal = 4.dp)
            .semantics {
                selected = on
                contentDescription = "$value $unit"
            },
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            value,
            fontSize = if (on) 48.sp else 32.sp,
            lineHeight = if (on) 48.sp else 33.sp,
            fontWeight = FontWeight.Bold,
            color = if (on) Color.White else Muted,
        )
        Text(
            unit,
            fontSize = 14.sp,
            lineHeight = 15.sp,
            color = if (on) MaterialTheme.colorScheme.secondary else Muted,
        )
    }
