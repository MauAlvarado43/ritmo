package dev.localfirst.ritmo.wear

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.*
import kotlinx.coroutines.*
import org.json.JSONObject

/** Android effects only. Screens, local transitions and transport live separately. */
class MainActivity : ComponentActivity() {
    private val work=CoroutineScope(SupervisorJob()+Dispatchers.Main)
    private var session by mutableStateOf<JSONObject?>(null)
    private var catalog by mutableStateOf(JSONObject())
    private var message by mutableStateOf("")
    private var busy by mutableStateOf(false)
    private var pending by mutableIntStateOf(0)
    private var sensorKind="workout"
    private var lastSave=0L
    private var trackingKey=""
    private val permissions=registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        if(hasTrackingPermission())launchSensor() else message="Tu sesión se guarda. No hay permisos para los sensores."
    }
    private fun hasSensorPermission():Boolean {
        val permission=if(Build.VERSION.SDK_INT>=36)"android.permission.health.READ_HEART_RATE" else Manifest.permission.BODY_SENSORS
        return checkSelfPermission(permission)==PackageManager.PERMISSION_GRANTED && checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION)==PackageManager.PERMISSION_GRANTED
    }
    private fun hasTrackingPermission()=hasSensorPermission() || (sensorKind=="run" && checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)==PackageManager.PERMISSION_GRANTED && checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION)==PackageManager.PERMISSION_GRANTED)
    private fun launchSensor(){runCatching {startForegroundService(Intent(this,PulseService::class.java).putExtra("kind",sensorKind).putExtra("activityId",session?.getJSONObject("session")?.getString("id")).putExtra("ownerGeneration",session?.getJSONObject("session")?.optInt("ownerGeneration",0) ?: 0))}.onFailure {message="Tu sesión se guarda; no se pudo activar Health Services."}}
    private fun sensor(){
        val s=session?.optJSONObject("session") ?: return
        trackingKey="${s.getString("id")}:${s.optInt("ownerGeneration")}"

        sensorKind=session?.optString("kind","workout") ?: "workout"
        if(hasSensorPermission() && (sensorKind!="run" || checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)==PackageManager.PERMISSION_GRANTED))launchSensor() else {
            val permission=if(Build.VERSION.SDK_INT>=36)"android.permission.health.READ_HEART_RATE" else Manifest.permission.BODY_SENSORS
            val required=mutableListOf(permission,Manifest.permission.ACTIVITY_RECOGNITION)
            if(Build.VERSION.SDK_INT>=33)required.add(Manifest.permission.POST_NOTIFICATIONS)
            if(sensorKind=="run")required.add(Manifest.permission.ACCESS_FINE_LOCATION)
            permissions.launch(required.toTypedArray())
        }
    }
    private fun stopSensor(){if(PulseUi.active.value)startService(Intent(this,PulseService::class.java).setAction("STOP"))}
    private suspend fun refresh(){
        val result=withContext(Dispatchers.IO){Triple(TrainingStore.active(this@MainActivity),WatchDashboard.load(this@MainActivity,System.currentTimeMillis()),PulseStore.db(this@MainActivity).training().pending().size)}
        session=result.first;catalog=result.second;pending=result.third
        val s=session?.optJSONObject("session")
        if(s==null) {stopSensor();trackingKey=""}
        else if(!s.isNull("timerStartedAtMs") && trackingKey!="${s.getString("id")}:${s.optInt("ownerGeneration")}") {
            if(s.optString("owner","watch")=="watch")sensor()
            else if(hasSensorPermission()) {sensorKind=session!!.optString("kind","workout");trackingKey="${s.getString("id")}:${s.optInt("ownerGeneration")}";launchSensor()}
        } else if(s.isNull("timerStartedAtMs") && PulseUi.active.value){stopSensor();trackingKey=""}
    }
    private fun edit(block:(JSONObject)->Unit,after:()->Unit={}) {
        if(busy || SystemClock.uptimeMillis()-lastSave<400)return
        val id=session?.getJSONObject("session")?.getString("id") ?: return
        busy=true;message=""
        work.launch {
            runCatching {withContext(Dispatchers.IO){TrainingStore.change(this@MainActivity,id,block)}}
                .onSuccess {session=it;after();refresh();work.launch(Dispatchers.IO){runCatching {TrainingStore.flush(this@MainActivity)}}}
                .onFailure {message=it.message ?: "No se guardó. Intenta de nuevo."}
            busy=false
        }
    }
    private fun start(routine:JSONObject?){
        if(busy || session!=null || SystemClock.uptimeMillis()-lastSave<400)return
        busy=true;message=""
        work.launch {
            runCatching {withContext(Dispatchers.IO){TrainingStore.start(this@MainActivity,routine)}}
                .onSuccess {session=it;sensor();refresh()}
                .onFailure {message=it.message ?: "No se pudo iniciar."}
            busy=false
            work.launch(Dispatchers.IO){runCatching {TrainingStore.flush(this@MainActivity)}}
        }
    }
    private fun entry(type:String,data:JSONObject,after:()->Unit){
        if(busy || SystemClock.uptimeMillis()-lastSave<400)return
        busy=true;message=""
        work.launch {
            runCatching {withContext(Dispatchers.IO){DailyEntryStore.save(this@MainActivity,type,data)}}
                .onSuccess {lastSave=SystemClock.uptimeMillis();refresh();after();message="Guardado en el reloj"}
                .onFailure {message=it.message ?: "No se guardó el registro."}
            busy=false
            work.launch(Dispatchers.IO){runCatching {TrainingStore.flush(this@MainActivity)}}
        }
    }
    override fun onCreate(savedInstanceState:Bundle?){
        super.onCreate(savedInstanceState)
        work.launch {
            refresh()

            while(isActive){
                withContext(Dispatchers.IO){runCatching {TrainingStore.flush(this@MainActivity);PulseStore.flush(this@MainActivity)}}
                refresh();delay(5000)
            }
        }
        setContent {
            val bpm by PulseUi.bpm.collectAsState();val at by PulseUi.measuredAt.collectAsState()
            var now by remember {mutableLongStateOf(System.currentTimeMillis())}
            LaunchedEffect(Unit){while(true){delay(1000);now=System.currentTimeMillis()}}
            val pulse=if(bpm!=null && now-at in 0..30000)"${bpm!!.toInt()} lpm${if(PulseStore.simulated())" · simulado" else ""}" else "— lpm · sin lectura reciente"
            RitmoWatchUi(session,catalog,busy,pending,now,pulse,message,
                onStart=::start,
                onChoose={id,extra->edit({TrainingSession.choose(it.getJSONObject("session"),id,System.currentTimeMillis(),extra)})},
                onSaveSet={id,reps,load->edit({val s=it.getJSONObject("session");require(s.optString("uiPhase")=="record"){"Esta serie ya se guardó."};TrainingSession.addSet(s,id,reps,load,System.currentTimeMillis())}){lastSave=SystemClock.uptimeMillis()}},
                onNext={val id=session?.getJSONObject("session")?.optString("selectedExerciseId");if(id!=null)edit({TrainingSession.choose(it.getJSONObject("session"),id,System.currentTimeMillis())})},
                onToggle={edit({TrainingSession.toggle(it.getJSONObject("session"),System.currentTimeMillis())}){
                    if(session!!.getJSONObject("session").isNull("timerStartedAtMs"))startService(Intent(this,PulseService::class.java).setAction("PAUSE")) else if(PulseUi.active.value)startService(Intent(this,PulseService::class.java).setAction("RESUME")) else sensor()
                }},
                onFinish={distance->edit({TrainingSession.finish(it,System.currentTimeMillis(),distance)}){stopSensor();session=null;lastSave=SystemClock.uptimeMillis();message="Actividad guardada"}},
                onDiscard={edit({TrainingSession.discard(it,System.currentTimeMillis())}){stopSensor();session=null;message="Sesión descartada"}},
                onSaveEntry=::entry,
                onDistance={distance->edit({it.getJSONObject("session").put("distanceMm",distance).put("distanceSource","manual");TrainingSession.touch(it.getJSONObject("session"),System.currentTimeMillis())})},
                onTakeControl={takeControl()},
            )
        }
    }
    private fun takeControl(){
        if(busy)return
        val active=session ?: return
        busy=true
        work.launch {
            runCatching {withContext(Dispatchers.IO){TrainingStore.requestControl(this@MainActivity,active)}}
                .onSuccess {message="Solicitando el control al teléfono…"}
                .onFailure {message="No se pudo solicitar el control."}
            busy=false
        }
    }
    override fun onDestroy(){work.cancel();super.onDestroy()}
}
