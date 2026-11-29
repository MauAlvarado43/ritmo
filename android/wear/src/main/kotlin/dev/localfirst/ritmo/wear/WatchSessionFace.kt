package dev.localfirst.ritmo.wear

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material.*
import org.json.JSONObject

/** All primary targets are 48 dp; content can scroll on smaller or enlarged displays.
 * Hardware Back returns to the exercise picker without an overlay on the timer.
 */
@Composable fun WatchSessionFace(
    session:JSONObject, exercise:JSONObject, phase:String, busy:Boolean, now:Long,pulse:String,
    reps:Int,load:Int,onReps:(Int)->Unit,onLoad:()->Unit,
    save:()->Unit,next:()->Unit,extra:()->Unit,pause:()->Unit,finish:()->Unit,
) {
    val primary=Color(0xFFC6A2FF);val muted=Color(0xFFAAA3BA)
    val running=!session.isNull("timerStartedAtMs")
    val count=exercise.getJSONArray("sets").length()
    val goal=if(exercise.isNull("targetSets"))null else exercise.getInt("targetSets")
    val bottomInset=if(LocalDensity.current.fontScale>1.15f)24.dp else 8.dp
    BoxWithConstraints(Modifier.fillMaxSize().background(Color(0xFF120F1C))) {
        Column(
            Modifier.fillMaxWidth().heightIn(min=maxHeight).verticalScroll(rememberScrollState()).padding(start=16.dp,end=16.dp,top=8.dp,bottom=bottomInset),
            horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center,
        ) {
            Row(Modifier.heightIn(min=20.dp).widthIn(max=140.dp),verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.spacedBy(8.dp)) {
                Text(TrainingSession.clock(TrainingSession.elapsed(session,now)),fontSize=16.sp,color=primary)
                if(!pulse.startsWith("—"))Text("${pulse.substringBefore(" ")} ${if(pulse.contains("simulado"))"sim" else "lpm"}",fontSize=9.sp,color=Color(0xFFEEAFC9))
            }
            Row(Modifier.fillMaxWidth().heightIn(min=24.dp).padding(horizontal=12.dp),horizontalArrangement=Arrangement.Center,verticalAlignment=Alignment.CenterVertically) {
                Text(exercise.getString("name"),fontSize=12.sp,maxLines=1,overflow=TextOverflow.Ellipsis,modifier=Modifier.weight(1f,false))
                Spacer(Modifier.width(5.dp))
                Text(if(phase=="done")"✓" else if(session.optBoolean("extraSet"))"Extra" else if(goal==null)"${count+1}" else "${count+1}/$goal",fontSize=10.sp,color=primary,modifier=Modifier.background(Color(0xFF382447),RoundedCornerShape(5.dp)).padding(horizontal=4.dp,vertical=1.dp))
            }
            if(phase=="record") {
                Row(Modifier.fillMaxWidth().heightIn(min=48.dp),horizontalArrangement=Arrangement.spacedBy(4.dp),verticalAlignment=Alignment.CenterVertically) {
                    WatchRepStep(false,busy){onReps((reps-1).coerceAtLeast(1))}
                    Column(Modifier.weight(1f).heightIn(min=48.dp).clickable(enabled=!busy,onClick=onLoad).semantics{contentDescription="Cambiar carga"},horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center) {
                        Text("$reps",fontSize=22.sp,lineHeight=23.sp)
                        Text("repeticiones",fontSize=9.sp,lineHeight=11.sp,color=muted)
                        Row(horizontalArrangement=Arrangement.spacedBy(3.dp)) {
                            SmallLoadBadge("${number(load/1000.0)} lb",Color(0xFF403025),Color(0xFFEDC29F))
                            SmallLoadBadge("${number(load/1000.0*0.45359237)} kg",Color(0xFF23374A),Color(0xFFB6D6F4))
                        }
                    }
                    WatchRepStep(true,busy){onReps((reps+1).coerceAtMost(1000))}
                }
            } else Column(Modifier.fillMaxWidth().heightIn(min=48.dp).clickable(enabled=!busy && phase=="done",onClick=extra),horizontalAlignment=Alignment.CenterHorizontally,verticalArrangement=Arrangement.Center) {
                Text(if(phase=="done")"Ejercicio completo" else "Serie guardada",fontSize=13.sp,color=primary)
                Text(if(phase=="done")"$count series · Añadir extra +" else "${(60-(TrainingSession.elapsed(session,now)-session.optLong("restElapsedMs"))/1000).coerceIn(0,60)} s · descanso",fontSize=11.sp,color=muted)
            }
            Spacer(Modifier.height(6.dp))
            Chip(
                onClick=if(phase=="record")save else next,enabled=!busy,
                modifier=Modifier.fillMaxWidth().padding(horizontal=12.dp).heightIn(min=48.dp),
                shape=RoundedCornerShape(16.dp),
                label={Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.spacedBy(6.dp,Alignment.CenterHorizontally),verticalAlignment=Alignment.CenterVertically){
                    WatchGlyph(if(phase=="record")WatchSymbol.Check else WatchSymbol.Play,Color(0xFF120F1C),Modifier.size(16.dp))
                    Text(if(phase=="record")"Guardar serie" else if(phase=="done")"Otro ejercicio" else "Siguiente serie",fontSize=12.sp)
                }},colors=ChipDefaults.primaryChipColors(),
            )
            Spacer(Modifier.height(6.dp))
            WatchSessionControls(running,busy,pause,finish)
        }
    }
}
@Composable private fun SmallLoadBadge(text:String,bg:Color,ink:Color){Text(text,fontSize=8.sp,lineHeight=10.sp,color=ink,maxLines=1,modifier=Modifier.background(bg,RoundedCornerShape(3.dp)).padding(horizontal=2.dp,vertical=1.dp))}
private fun number(value:Double)=if(value%1.0==0.0)"${value.toInt()}" else "%.1f".format(value)
