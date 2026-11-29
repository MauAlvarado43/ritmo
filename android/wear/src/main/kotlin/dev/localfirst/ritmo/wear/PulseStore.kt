package dev.localfirst.ritmo.wear

import android.content.Context
import android.net.Uri
import android.os.Build
import androidx.room.Room
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import kotlinx.coroutines.tasks.await
import org.json.JSONObject
import java.security.MessageDigest
import java.util.UUID

object PulseStore {
    val MIGRATION_1_2 = object : androidx.room.migration.Migration(1, 2) {
            override fun migrate(db: androidx.sqlite.db.SupportSQLiteDatabase) {
                db.execSQL("CREATE TABLE IF NOT EXISTS training_records (id TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL, payloadJson TEXT NOT NULL, sha256 TEXT NOT NULL, revision INTEGER NOT NULL, acknowledgedRevision INTEGER NOT NULL)")
            }
        }

    @Volatile private var instance: PulseDatabase? = null
    fun db(context: Context): PulseDatabase = instance ?: synchronized(this) {
        instance ?: Room.databaseBuilder(context.applicationContext, PulseDatabase::class.java, "${context.noBackupFilesDir}/pulse.sqlite").addMigrations(MIGRATION_1_2).build().also { instance = it }
    }
    fun device(context: Context): String = synchronized(this) {
        val file = java.io.File(context.noBackupFilesDir, "device-id")
        if (file.exists()) file.readText().trim() else UUID.randomUUID().toString().also { file.writeText(it) }
    }
    fun simulated(): Boolean = Build.FINGERPRINT.startsWith("generic") || Build.MODEL.contains("sdk_gwear") || Build.HARDWARE.contains("ranchu") || Build.HARDWARE.contains("goldfish")
    fun save(context: Context, bpm: Double, at: Long): HeartRecord {
        val id = UUID.randomUUID().toString()
        val json = JSONObject().put("version", 1).put("id", id).put("deviceId", device(context)).put("bpmMilli", kotlin.math.round(bpm * 1000).toInt()).put("measuredAtMs", at).put("simulated", simulated()).toString()
        val hash = MessageDigest.getInstance("SHA-256").digest(json.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }
        val record = HeartRecord().apply { this.id = id; payloadJson = json; sha256 = hash; measuredAtMs = at }
        db(context).samples().insert(record)
        return record
    }
    fun transportDisabled(context:Context)=simulated() && context.getSharedPreferences("emulator-qa",Context.MODE_PRIVATE).getBoolean("disableTransport",false)
    suspend fun flush(context: Context) {
        if(transportDisabled(context))return
        val client = Wearable.getDataClient(context)
        // Recover missed ACK callbacks after process death/reconnection.
        val buffer = client.dataItems.await()
        val acks = mutableListOf<Pair<String, String>>()
        try {
            for (item in buffer) {
                if ((item.uri.path ?: "").startsWith("/fitness/v1/pulse-ack/")) {
                    val hash = com.google.android.gms.wearable.DataMapItem.fromDataItem(item).dataMap.getString("sha256") ?: continue
                    acks.add((item.uri.lastPathSegment ?: "") to hash)
                }
            }
        } finally { buffer.release() }
        for ((id, hash) in acks) acceptAck(context, id, hash)
        for (record in db(context).samples().pending()) {
            val request = PutDataMapRequest.create("/fitness/v1/pulse/${record.id}")
            request.dataMap.putString("payloadJson", record.payloadJson)
            request.dataMap.putString("sha256", record.sha256)
            client.putDataItem(request.asPutDataRequest().setUrgent()).await()
        }
    }
    suspend fun acceptAck(context: Context, id: String, hash: String) {
        val dao = db(context).samples()
        if (dao.acknowledge(id, hash) == 0) return
        // Acknowledged only after the phone commits SQLite; retain the Room sample.
        val client = Wearable.getDataClient(context)
        client.deleteDataItems(Uri.parse("wear://*/fitness/v1/pulse/$id")).await()
        client.deleteDataItems(Uri.parse("wear://*/fitness/v1/pulse-ack/$id")).await()
    }
}
