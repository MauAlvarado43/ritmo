package dev.localfirst.ritmo.wear

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.foundation.lazy.ScalingLazyColumn
import androidx.wear.compose.foundation.lazy.rememberScalingLazyListState
import androidx.wear.compose.material.*
import org.json.JSONObject

/** Only the exercise list scrolls. Session actions remain in a safe bottom area. */
@Composable internal fun WatchExercisePicker(
    session: JSONObject, exercises: List<JSONObject>, busy: Boolean, now: Long,
    pulse: String, completedOpen: Boolean, toggleCompleted: () -> Unit,
    choose: (String) -> Unit, pause: () -> Unit, finish: () -> Unit,
) {
    val waiting=exercises.filter {it.isNull("targetSets") || it.getJSONArray("sets").length()<it.optInt("targetSets")}
    val done=exercises.filter { !it.isNull("targetSets") && it.getJSONArray("sets").length()>=it.optInt("targetSets") }
    val bottomInset=if(LocalDensity.current.fontScale>1.15f)24.dp else 10.dp
    Column(Modifier.fillMaxSize().background(Color(0xFF120F1C)).padding(start=16.dp,end=16.dp,top=10.dp,bottom=bottomInset),horizontalAlignment=Alignment.CenterHorizontally) {
        Row(Modifier.widthIn(max=140.dp),verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.spacedBy(8.dp)) {
            Text(TrainingSession.clock(TrainingSession.elapsed(session,now)),fontSize=16.sp,color=Color(0xFFC6A2FF))
            if(!pulse.startsWith("—"))Text("${pulse.substringBefore(" ")} ${if(pulse.contains("simulado"))"sim" else "lpm"}",fontSize=9.sp,color=Color(0xFFEEAFC9))
        }
        Text("Elige ejercicio",fontSize=14.sp,modifier=Modifier.padding(top=2.dp,bottom=6.dp))
        ScalingLazyColumn(
            state=rememberScalingLazyListState(initialCenterItemIndex=0),autoCentering=null,
            modifier=Modifier.weight(1f).fillMaxWidth(),contentPadding=PaddingValues(vertical=4.dp),
            verticalArrangement=Arrangement.spacedBy(10.dp),
        ) {
            for(e in waiting)item { ExerciseChoice(e,busy,choose) }
            if(waiting.isEmpty())item { Text("Ejercicios completos",fontSize=12.sp,color=Color(0xFFAAA3BA)) }
            if(done.isNotEmpty())item {
                Chip(onClick=toggleCompleted,enabled=!busy,modifier=Modifier.fillMaxWidth().heightIn(min=48.dp),shape=RoundedCornerShape(16.dp),colors=ChipDefaults.secondaryChipColors(),label={Text("Terminados · ${done.size}",fontSize=12.sp)},secondaryLabel={Text(if(completedOpen)"Ocultar" else "Ver ejercicios",fontSize=10.sp)})
            }
            if(completedOpen)for(e in done)item { ExerciseChoice(e,busy,choose) }
        }
        Spacer(Modifier.height(8.dp))
        WatchSessionControls(!session.isNull("timerStartedAtMs"),busy,pause,finish)
    }
}

@Composable private fun ExerciseChoice(e: JSONObject,busy: Boolean,choose: (String)->Unit) {
    Chip(
        onClick={choose(e.getString("id"))},enabled=!busy,
        modifier=Modifier.fillMaxWidth().heightIn(min=56.dp),shape=RoundedCornerShape(16.dp),
        colors=ChipDefaults.secondaryChipColors(backgroundColor=Color(0xFF211A31)),
        label={Text(e.getString("name"),fontSize=13.sp,maxLines=2,overflow=TextOverflow.Ellipsis)},
        secondaryLabel={Text("${e.optString("muscleGroup")} · ${e.getJSONArray("sets").length()}${if(e.isNull("targetSets"))"" else "/${e.optInt("targetSets")}"} series",fontSize=10.sp,color=Color(0xFFAAA3BA))},
    )
}
