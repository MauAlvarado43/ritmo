package dev.localfirst.ritmo.wear

import android.Manifest
import android.app.*
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.SystemClock
import androidx.health.services.client.*
import androidx.health.services.client.data.*
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.guava.await
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import org.json.JSONObject

object PulseUi {
    val bpm=MutableStateFlow<Double?>(null)
    val message=MutableStateFlow("Inicia una actividad para medir desde tu reloj.")
    val active=MutableStateFlow(false)
    val pending=MutableStateFlow(0)
    val measuredAt=MutableStateFlow(0L)
}
class PulseService : Service() {
    private val work=CoroutineScope(SupervisorJob()+Dispatchers.IO)
    private val commands=Mutex()
    private val client by lazy {HealthServices.getClient(this).exerciseClient}
    private var lastRecorded=0L
    @Volatile private var trackerId=""
    @Volatile private var trackingToken=""
    @Volatile private var episodeFloor=Long.MAX_VALUE
    private var requestedType=ExerciseType.WORKOUT
    private var flushJob:Job?=null
    private val callback=object:ExerciseUpdateCallback {
        override fun onRegistered(){}
        override fun onRegistrationFailed(throwable:Throwable){PulseUi.message.value="No se pudo activar el sensor.";stopSelf()}
        override fun onLapSummaryReceived(lapSummary:ExerciseLapSummary){}
        override fun onAvailabilityChanged(dataType:DataType<*,*>,availability:Availability){if(dataType==DataType.HEART_RATE_BPM)PulseUi.message.value="Ajusta bien el reloj para medir el pulso."}
        override fun onExerciseUpdateReceived(update:ExerciseUpdate){
            val distance=update.latestMetrics.getData(DataType.DISTANCE_TOTAL)?.total
            val target=trackerId;val token=trackingToken
            if(distance!=null && target.isNotEmpty() && (update.startTime?.toEpochMilli() ?: 0L)>=episodeFloor)work.launch {runCatching {DistanceStore.record(this@PulseService,target,distance,token)}}
            if(update.exerciseStateInfo.state.isEnded){PulseUi.active.value=false;PulseUi.message.value="Medición finalizada.";return}
            for(point in update.latestMetrics.getData(DataType.HEART_RATE_BPM)){
                val bpm=point.value
                if(!bpm.isFinite() || bpm<10 || bpm>400)continue
                val at=System.currentTimeMillis()-SystemClock.elapsedRealtime()+point.timeDurationFromBoot.toMillis()
                PulseUi.bpm.value=bpm;PulseUi.measuredAt.value=at
                PulseUi.message.value=if(PulseStore.simulated())"SIMULADO · emulador Wear OS" else "Lectura de Health Services"
                if(at-lastRecorded>=5000){lastRecorded=at;work.launch{PulseStore.save(this@PulseService,bpm,at);PulseUi.pending.value=PulseStore.db(this@PulseService).samples().pendingCount();runCatching{PulseStore.flush(this@PulseService)}}}
            }
        }
    }
    override fun onCreate(){
        super.onCreate()
        getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel("pulse","Medición durante actividad",NotificationManager.IMPORTANCE_LOW))
    }
    private fun foreground(gps:Boolean){
        val open=PendingIntent.getActivity(this,0,Intent(this,MainActivity::class.java),PendingIntent.FLAG_IMMUTABLE)
        val notification=Notification.Builder(this,"pulse").setContentTitle("Ritmo · Actividad en curso").setContentText("Midiendo desde el reloj. Abre Ritmo para pausar o finalizar.").setSmallIcon(R.drawable.ritmo_mark).setContentIntent(open).setOngoing(true).build()
        if(Build.VERSION.SDK_INT>=34)startForeground(1,notification,ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH or if(gps)ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION else 0) else startForeground(1,notification)
    }
    private suspend fun measure(intent:Intent?){
        val type=if(intent?.getStringExtra("kind")=="run")ExerciseType.RUNNING else ExerciseType.WORKOUT
        val id=intent?.getStringExtra("activityId") ?: ""
        val token="$id:${intent?.getIntExtra("ownerGeneration",0) ?: 0}"
        val gps=type==ExerciseType.RUNNING && checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)==PackageManager.PERMISSION_GRANTED
        foreground(gps)
        val caps=client.getCapabilitiesAsync().await()
        require(type in caps.supportedExerciseTypes){"Este reloj no ofrece Health Services para esta actividad."}
        val supported=caps.getExerciseTypeCapabilities(type).supportedDataTypes
        val data=mutableSetOf<DataType<*,*>>()
        val body=if(Build.VERSION.SDK_INT>=36)"android.permission.health.READ_HEART_RATE" else Manifest.permission.BODY_SENSORS
        if(DataType.HEART_RATE_BPM in supported && checkSelfPermission(body)==PackageManager.PERMISSION_GRANTED)data.add(DataType.HEART_RATE_BPM)
        if(type==ExerciseType.RUNNING && DataType.DISTANCE_TOTAL in supported)data.add(DataType.DISTANCE_TOTAL)
        require(data.isNotEmpty()){ "No hay métricas compatibles en este reloj." }
        var existing=client.getCurrentExerciseInfoAsync().await()
        require(existing.exerciseTrackedStatus!=ExerciseTrackedStatus.OTHER_APP_IN_PROGRESS){"Finaliza el ejercicio activo en Samsung Health u otra app."}
        val stored=withContext(Dispatchers.IO){PulseStore.db(this@PulseService).training().get("health-owner")?.let{JSONObject(it.payloadJson)}}
        if(existing.exerciseTrackedStatus==ExerciseTrackedStatus.OWNED_EXERCISE_IN_PROGRESS && stored?.optString("token")!=token){trackerId="";episodeFloor=Long.MAX_VALUE;client.endExerciseAsync().await();existing=client.getCurrentExerciseInfoAsync().await()}
        val reuse=existing.exerciseTrackedStatus==ExerciseTrackedStatus.OWNED_EXERCISE_IN_PROGRESS
        val meterToken=if(reuse)stored?.optString("meterToken")?.takeIf {it.isNotBlank()} ?: "$token:${java.util.UUID.randomUUID()}" else "$token:${java.util.UUID.randomUUID()}"
        trackerId=id;trackingToken=meterToken;requestedType=type
        episodeFloor=if(reuse)0L else System.currentTimeMillis()
        if(id.isNotEmpty())DistanceStore.prepare(this,id,reuse,meterToken)
        client.setUpdateCallback(callback)
        if(!reuse)client.startExerciseAsync(ExerciseConfig(exerciseType=type,dataTypes=data,isAutoPauseAndResumeEnabled=false,isGpsEnabled=gps)).await()
        val owner=JSONObject().put("activityId",id).put("token",token).put("meterToken",meterToken).toString()
        PulseStore.db(this).training().save(TrainingRecord().apply {this.id="health-owner";kind="ui";payloadJson=owner;sha256=TrainingStore.hash(owner)})
        PulseUi.active.value=true;PulseUi.message.value="Esperando los sensores…"
        flushJob?.cancel()
        flushJob=work.launch {while(isActive){runCatching {PulseStore.flush(this@PulseService);TrainingStore.flush(this@PulseService)};delay(15000)}}
    }
    override fun onStartCommand(intent:Intent?,flags:Int,startId:Int):Int {
        work.launch {commands.withLock {
            try {
                when(intent?.action){
                    "STOP"->{flushJob?.cancel();val info=client.getCurrentExerciseInfoAsync().await();if(info.exerciseTrackedStatus==ExerciseTrackedStatus.OWNED_EXERCISE_IN_PROGRESS)client.endExerciseAsync().await();PulseUi.active.value=false;stopForeground(STOP_FOREGROUND_REMOVE);stopSelf(startId)}
                    "PAUSE"->client.pauseExerciseAsync().await()
                    "RESUME"->client.resumeExerciseAsync().await()
                    else->measure(intent)
                }
            } catch(e:Exception){if(e !is CancellationException){PulseUi.message.value=e.message ?: "No se pudo activar la medición.";if(intent?.action==null){PulseUi.active.value=false;stopSelf(startId)}}}
        }}
        return START_NOT_STICKY
    }
    override fun onBind(intent:Intent?):IBinder?=null
    override fun onDestroy(){PulseUi.active.value=false;client.clearUpdateCallbackAsync(callback);work.cancel();super.onDestroy()}
}
