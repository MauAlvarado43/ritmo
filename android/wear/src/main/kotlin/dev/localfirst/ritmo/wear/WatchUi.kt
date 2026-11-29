package dev.localfirst.ritmo.wear

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.platform.LocalContext
import android.widget.Toast
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material.*
import androidx.wear.compose.foundation.lazy.ScalingLazyColumn
import androidx.wear.compose.foundation.lazy.rememberScalingLazyListState
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate

private val purple=Color(0xFFC6A2FF)
private val muted=Color(0xFFAAA3BA)
private val panel=Color(0xFF211A31)

@Composable fun RitmoWatchUi(
    envelope:JSONObject?, catalog:JSONObject, busy:Boolean, pending:Int, now:Long,
    pulse:String, message:String,
    onStart:(JSONObject?)->Unit,
    onChoose:(String?,Boolean)->Unit,
    onSaveSet:(String,Int,Int)->Unit,
    onNext:()->Unit,onToggle:()->Unit,
    onFinish:(Long)->Unit,onDiscard:()->Unit,
    onSaveEntry:(String,JSONObject,()->Unit)->Unit,
    onDistance:(Long)->Unit,
    onTakeControl:()->Unit,
) {
    val context=LocalContext.current
    LaunchedEffect(message) {if(message.isNotBlank())Toast.makeText(context,message,Toast.LENGTH_SHORT).show()}
    val s=envelope?.optJSONObject("session")
    val sessionId=s?.optString("id")
    var screen by rememberSaveable(sessionId) { mutableStateOf(if(s==null)"home" else "session") }
    var completedOpen by rememberSaveable(sessionId) { mutableStateOf(false) }
    val selected=s?.optString("selectedExerciseId")?.takeUnless {it=="null" || it.isBlank()}
    val exercises=s?.optJSONArray("exercises")?.objects() ?: emptyList()
    val current=exercises.firstOrNull {it.optString("id")==selected}
    val phase=s?.optString("uiPhase",if(current==null)"pick" else "record") ?: "pick"
    var reps by rememberSaveable(sessionId,selected,phase) { mutableIntStateOf(current?.optInt("lastReps",current.optInt("targetReps",10)) ?: 10) }
    var load by rememberSaveable(sessionId,selected,phase) { mutableIntStateOf(current?.optInt("lastMilliLb",current.optInt("defaultMilliLb",0)) ?: 0) }
    var editText by rememberSaveable { mutableStateOf("") }
    var field by rememberSaveable { mutableStateOf("") }
    var weight by rememberSaveable { mutableStateOf<Int?>(null) }
    var waist by rememberSaveable { mutableStateOf<Int?>(null) }
    var water by rememberSaveable { mutableIntStateOf(250) }
    var portions by rememberSaveable { mutableIntStateOf(1000) }
    var selectedRoutine by rememberSaveable { mutableStateOf("") }
    var selectedMenu by rememberSaveable { mutableStateOf("") }
    var error by rememberSaveable { mutableStateOf("") }
    val running=s!=null && !s.isNull("timerStartedAtMs")
    val own=s?.optString("owner","watch")!="phone"
    fun back() {
        error=""
        when(screen) {
            "load","distance" -> screen="session"
            "measure-value" -> screen="measures"
            "meal-value" -> screen="meals"
            "sleep" -> screen="summary"
            "routine-detail" -> screen="routines"
            "session" -> if(own && current!=null)onChoose(null,false) else screen="home"
            else -> screen=if(s==null)"home" else "session"
        }
    }
    BackHandler(enabled=screen!="home") { back() }
    MaterialTheme(colors=Colors(primary=purple,onPrimary=Color(0xFF120F1C),background=Color(0xFF120F1C),surface=panel)) {
        if(screen=="session" && s!=null && own && envelope.optString("kind")=="workout" && current!=null && phase in listOf("record","rest","done")) {
            WatchSessionFace(s,current,phase,busy,now,pulse,reps,load,{reps=it},{editText="${load/1000.0}";screen="load"},
                {onSaveSet(current.getString("id"),reps,load)},
                {if(phase=="done")onChoose(null,false) else onNext()},{onChoose(current.getString("id"),true)},onToggle,{screen="finish"})
            return@MaterialTheme
        }
        if(screen=="session" && s!=null && own && envelope.optString("kind")=="workout" && (current==null || phase=="pick")) {
            WatchExercisePicker(s,exercises,busy,now,pulse,completedOpen,{completedOpen=!completedOpen},
                {onChoose(it,false)},onToggle,{screen="finish"})
            return@MaterialTheme
        }
        if(screen=="finish" && s!=null) {
            val count=exercises.sumOf {it.getJSONArray("sets").length()}
            val empty=envelope.optString("kind")=="workout" && count==0
            WatchSessionConfirmation("¿Terminamos?",if(empty)"Sin series. Tu rutina se conserva." else "${if(envelope.optString("kind")=="run")"Se guardará la carrera" else "$count series registradas"}. Vuelves a Inicio.",
                if(empty)"Cerrar sin guardar" else "Guardar y terminar",busy,
                {if(empty)onDiscard() else onFinish(s.optLong("distanceMm"))},{screen="session"},if(empty)null else ({screen="discard"}))
            return@MaterialTheme
        }
        if(screen=="discard" && s!=null) {
            WatchSessionConfirmation("¿Descartar sesión?","Se borran sus registros. Tu rutina se conserva.","Descartar",busy,onDiscard,{screen="session"})
            return@MaterialTheme
        }
        val list=rememberScalingLazyListState(initialCenterItemIndex=0)
        LaunchedEffect(screen,sessionId,selected,phase) { list.scrollToItem(0) }
        ScalingLazyColumn(state=list,autoCentering=null,modifier=Modifier.fillMaxSize().background(Color(0xFF120F1C)),
            contentPadding=PaddingValues(horizontal=18.dp,vertical=22.dp),horizontalAlignment=Alignment.CenterHorizontally,
            verticalArrangement=Arrangement.spacedBy(12.dp)) {
            item { Row(verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.Center,modifier=Modifier.fillMaxWidth()) {
                if(screen!="home")Box(modifier=Modifier.size(48.dp).clickable(enabled=!busy){back()}.semantics{contentDescription="Volver"},contentAlignment=Alignment.Center) {Text("‹",fontSize=24.sp,color=muted)}
                Column(horizontalAlignment=Alignment.CenterHorizontally,modifier=Modifier.weight(1f)) {
                    Text(if(s!=null && screen=="session") s.optString("title") else "RITMO",fontSize=10.sp,color=muted,maxLines=1,overflow=TextOverflow.Ellipsis)
                    if(s!=null && screen=="session")Text(TrainingSession.clock(TrainingSession.elapsed(s,now)),fontSize=18.sp,color=purple)
                }
                if(screen!="home")Spacer(Modifier.width(32.dp))
            }}
            if(message.isNotEmpty())item {Text(message,fontSize=11.sp,color=muted,textAlign=TextAlign.Center)}
            when(screen) {
                "home" -> {
                    item {WatchAction("${catalog.optJSONObject("summary")?.optLong("activityMinutes",0) ?: 0} min de actividad","Ver resumen de hoy",busy){screen="summary"}}
                    if(s!=null)item {WatchAction("Continuar ${s.optString("title")}","Tu sesión sigue activa",busy,primary=true){screen="session"}}
                    item {WatchAction("Entrenar",if(s!=null)"Actividad en curso" else null,busy || s!=null){screen="routines"}}
                    item {WatchAction("Correr",if(s!=null)"Actividad en curso" else "Cronómetro, distancia y pulso",busy || s!=null){onStart(null)}}
                    item {WatchAction("Medidas","Peso y cintura juntos",busy){weight=catalog.optJSONObject("lastMeasures")?.intOrNull("weightGrams");waist=catalog.optJSONObject("lastMeasures")?.intOrNull("waistMm");screen="measures"}}
                    item {WatchAction("Comida","Usar un menú guardado",busy){screen="meals"}}
                    item {WatchAction("Agua",null,busy){screen="water"}}
                }
                "routines" -> {
                    item {WatchTitle("Elige rutina")}
                    val plans=catalog.optJSONArray("routines")?.objects() ?: emptyList()
                    for(r in plans)item {WatchAction(r.getString("name"),"${r.getJSONArray("exercises").length()} ejercicios",busy){selectedRoutine=r.optString("id");screen="routine-detail"}}
                    if(plans.isEmpty())item {WatchNote("Crea una rutina en el teléfono. Se guardará aquí para usarla sin conexión.")}
                }
                "routine-detail" -> {
                    val routine=catalog.optJSONArray("routines")?.objects()?.firstOrNull {it.optString("id")==selectedRoutine}
                    if(routine==null)item {WatchNote("Esta rutina ya no está disponible.")}
                    else {
                        item {WatchTitle(routine.getString("name"))}
                        for(e in routine.getJSONArray("exercises").objects()) item {
                            Column(Modifier.fillMaxWidth().background(panel,RoundedCornerShape(16.dp)).padding(14.dp)) {
                                Text(e.getString("name"),fontSize=14.sp)
                                Spacer(Modifier.height(5.dp))
                                Text("${e.optString("muscleGroup")} · ${e.optInt("targetSets")} × ${e.optInt("targetReps")} repeticiones",fontSize=11.sp,color=muted)
                                Text("${"%.1f".format(e.optInt("defaultMilliLb")/1000.0)} lb",fontSize=11.sp,color=Color(0xFFEDC29F))
                            }
                        }
                        item {WatchAction("Iniciar rutina",null,busy,primary=true){onStart(routine)}}
                    }
                }
                "summary" -> {
                    item {WatchTitle("Hoy, a tu ritmo")}
                    val summary=catalog.optJSONObject("summary") ?: JSONObject()
                    item {WatchMetric("Actividad","${summary.optLong("activityMinutes",0)} min")}
                    item {WatchMetric("Rendimiento",if(summary.isNull("score"))"—" else "${summary.optInt("score")}")}
                    item {WatchAction("Sueño",summary.optLong("sleepMs").takeUnless {summary.isNull("sleepMs") }?.let(::hours) ?: "Sin registro",busy){screen="sleep"}}
                    item {WatchMetric("Comida","${summary.optInt("kcal",0)} kcal")}
                    item {WatchMetric("Agua","${summary.optInt("waterMl",0)} ml")}
                    item {WatchNote("Resumen del teléfono + registros locales pendientes")}
                }
                "sleep" -> {
                    item {WatchTitle("Tu última noche")}
                    val summary=catalog.optJSONObject("summary") ?: JSONObject()
                    item {WatchMetric(if(summary.optBoolean("sleepHasStages"))"Tiempo dormido" else "Duración registrada",if(summary.isNull("sleepMs"))"Sin registro" else hours(summary.getLong("sleepMs")))}
                    val phases=summary.optJSONObject("sleepPhases") ?: JSONObject()
                    for((key,label) in listOf("awake" to "Despierto","rem" to "REM","light" to "Ligero","deep" to "Profundo"))item {WatchMetric(label,if(phases.isNull(key))"No disponible" else hours(phases.getLong(key)))}
                    item {WatchNote("Se importa automáticamente en el teléfono con Health Connect.")}
                }
                "session" -> {
                    if(s==null)item {WatchNote("Tu sesión ya terminó.")}
                    else if(!own) {
                        item {WatchTitle("Sesión del teléfono")}
                        item {WatchNote("${s.optString("title")} · los mismos ejercicios y el mismo tiempo")}
                        item {WatchAction("Continuar aquí",null,busy,primary=true){onTakeControl()}}
                    } else if(envelope.getString("kind")=="run") {
                        item {WatchTitle(if(running)"Corriendo" else "En pausa")}
                        item {WatchAction("${"%.2f".format(s.optLong("distanceMm")/1000000.0)} km",if(s.optString("distanceSource")=="health-services")"Health Services · aproximación" else "Toca para indicar distancia",busy){editText="${s.optLong("distanceMm")/1000000.0}";screen="distance"}}
                        item {Text(pulse,color=Color(0xFFEEAFC9),fontSize=15.sp)}
                        item {WatchSessionControls(running,busy,onToggle,{screen="finish"})}
                    } else {
                        item {WatchNote("Elige un ejercicio para continuar.")}
                        item {WatchAction("Elegir ejercicio",null,busy){onChoose(null,false)}}
                    }
                }
                "load","distance","measure-value" -> {
                    val label=if(screen=="load")"Carga (lb)" else if(screen=="distance")"Distancia (km)" else if(field=="weight")"Peso (kg)" else "Cintura (cm)"
                    item {WatchTitle(label)}
                    item {BasicTextField(value=editText,onValueChange={editText=it;error=""},enabled=!busy,textStyle=TextStyle(color=Color.White,fontSize=26.sp,textAlign=TextAlign.Center),keyboardOptions=KeyboardOptions(keyboardType=KeyboardType.Decimal),singleLine=true,modifier=Modifier.fillMaxWidth().heightIn(min=48.dp).background(panel,RoundedCornerShape(14.dp)).padding(12.dp))}
                    item {WatchAction("Aplicar",null,busy,primary=true){
                        val number=editText.replace(',','.').toDoubleOrNull()
                        val max=if(screen=="load")4400.0 else if(screen=="distance")1000.0 else if(field=="weight")500.0 else 300.0
                        val min=if(screen=="load" || screen=="distance")0.0 else if(field=="weight")1.0 else 20.0
                        if(number==null || !number.isFinite() || number<min || number>max){error="Usa un valor entre $min y $max"}
                        else if(screen=="load"){load=kotlin.math.round(number*1000).toInt();screen="session"}
                        else if(screen=="distance"){onDistance(kotlin.math.round(number*1000000).toLong());screen="session"}
                        else {if(field=="weight")weight=kotlin.math.round(number*1000).toInt() else waist=kotlin.math.round(number*10).toInt();screen="measures"}
                    }}
                }
                "measures" -> {
                    item {WatchTitle("Peso y cintura")}
                    item {WatchAction("Peso",weight?.let {"${"%.1f".format(it/1000.0)} kg"} ?: "Indica tu peso",busy){field="weight";editText=weight?.let {"${it/1000.0}"}?:"";screen="measure-value"}}
                    item {WatchAction("Cintura",waist?.let {"${"%.1f".format(it/10.0)} cm"} ?: "Indica tu cintura",busy){field="waist";editText=waist?.let {"${it/10.0}"}?:"";screen="measure-value"}}
                    item {WatchAction("Guardar ambas",null,busy || weight==null || waist==null,primary=true){onSaveEntry("body",JSONObject().put("weightGrams",weight).put("waistMm",waist)){screen="home"}}}
                    item {WatchNote("Hoy · confirma ambos valores")}
                }
                "meals" -> {
                    item {WatchTitle("¿Qué comiste?")}
                    val menus=(catalog.optJSONArray("menus")?.objects() ?: emptyList())+(catalog.optJSONArray("foods")?.objects() ?: emptyList())
                    for(menu in menus)item {WatchAction(menu.getString("name"),"${menu.getInt("kcal")} kcal por porción",busy){selectedMenu=menu.toString();portions=1000;screen="meal-value"}}
                    if(menus.isEmpty())item {WatchNote("Crea un menú en el teléfono. Podrás reutilizarlo aquí incluso sin conexión.")}
                }
                "meal-value" -> {
                    val menu=selectedMenu.takeIf {it.isNotBlank()}?.let {JSONObject(it)}
                    if(menu!=null){
                        item {WatchTitle(menu.getString("name"))}
                        item {Row(verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.spacedBy(8.dp)){WatchStep("−","Media porción menos",busy){portions=(portions-500).coerceAtLeast(500)};Text("${portions/1000.0}",fontSize=24.sp);WatchStep("+","Media porción más",busy){portions=(portions+500).coerceAtMost(10000)}}}
                        item {WatchNote("${(menu.getInt("kcal").toLong()*portions+500)/1000} kcal · Hoy")}
                        item {WatchAction("Guardar comida",null,busy,primary=true){val data=DailyEntryStore.meal(menu,portions);if(data.getInt("kcal")>20000)error="La comida supera 20000 kcal" else onSaveEntry("meal",data){screen="home"}}}
                    } else item {WatchNote("Este menú ya no está disponible.")}
                }
                "water" -> {
                    item {WatchTitle("Tu agua")}
                    item {Row(verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.spacedBy(8.dp)){WatchStep("−","Reducir agua",busy){water=(water-50).coerceAtLeast(50)};Text("$water ml",fontSize=22.sp);WatchStep("+","Aumentar agua",busy){water=(water+50).coerceAtMost(10000)}}}
                    item {WatchAction("Guardar agua",null,busy,primary=true){onSaveEntry("water",JSONObject().put("amountMl",water)){screen="home"}}}
                }
            }
            if(error.isNotEmpty())item {Text(error,color=Color(0xFFF0A8DD),fontSize=12.sp,textAlign=TextAlign.Center)}
            item {WatchNote(if(pending>0) "$pending envíos pendientes · guardados en el reloj" else "Guardado local · sincronización automática")}
            item {Spacer(Modifier.height(20.dp))}
        }
    }
}

@Composable private fun WatchTitle(text:String){Text(text,fontSize=18.sp,textAlign=TextAlign.Center,modifier=Modifier.padding(vertical=8.dp))}
@Composable private fun WatchNote(text:String){Text(text,fontSize=11.sp,color=muted,textAlign=TextAlign.Center,modifier=Modifier.padding(vertical=4.dp))}
@Composable private fun WatchMetric(label:String,value:String){Column(Modifier.fillMaxWidth().background(panel,RoundedCornerShape(18.dp)).padding(14.dp)){Text(label,fontSize=11.sp,color=muted);Text(value,fontSize=22.sp,color=purple)}}
@Composable private fun WatchAction(label:String,subtitle:String?,busy:Boolean,primary:Boolean=false,click:()->Unit){
    Chip(modifier=Modifier.fillMaxWidth().heightIn(min=56.dp),shape=RoundedCornerShape(16.dp),enabled=!busy,onClick=click,colors=if(primary)ChipDefaults.primaryChipColors() else ChipDefaults.secondaryChipColors(backgroundColor=panel),label={Text(label,fontSize=14.sp)},secondaryLabel=subtitle?.let{{Text(it,fontSize=11.sp,color=muted)}})
}
@Composable private fun WatchStep(label:String,description:String,busy:Boolean,click:()->Unit){
    Box(Modifier.size(48.dp).clickable(enabled=!busy,onClick=click).semantics{contentDescription=description},contentAlignment=Alignment.Center){
        Box(Modifier.size(36.dp).border(1.dp,Color(0xFF655377),RoundedCornerShape(12.dp)),contentAlignment=Alignment.Center){Text(label,fontSize=23.sp,color=purple)}
    }
}
fun JSONArray.objects():List<JSONObject> = (0 until length()).map {getJSONObject(it)}
private fun JSONObject.intOrNull(key:String):Int? = if(isNull(key))null else getInt(key)
private fun hours(ms:Long)="${ms/3600000} h ${ms/60000%60} min"
