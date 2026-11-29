package dev.localfirst.fitness_local_first

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent

class MainActivity : FlutterFragmentActivity() {
    private var healthBridge: HealthConnectBridge? = null
    private var reminderBridge: ReminderBridge? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        healthBridge = HealthConnectBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        reminderBridge = ReminderBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        WatchBridge.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.localfirst.fitness/storage")
            .setMethodCallHandler { call, result ->
                if (call.method != "getNoBackupDirectory") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val directory = noBackupFilesDir
                if (directory.isDirectory || directory.mkdirs()) {
                    result.success(directory.absolutePath)
                } else {
                    result.error("STORAGE_UNAVAILABLE", "No se pudo abrir el almacenamiento privado.", null)
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        reminderBridge?.onNewIntent(intent)
    }

    override fun onDestroy() {
        healthBridge?.close()
        reminderBridge?.close()
        super.onDestroy()
    }
}
