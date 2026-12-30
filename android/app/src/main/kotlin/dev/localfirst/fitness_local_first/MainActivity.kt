package dev.localfirst.fitness_local_first

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.view.WindowManager

class MainActivity : FlutterFragmentActivity() {
    private var healthBridge: HealthLink? = null
    private var watchBridge: WatchLink? = null
    private var reminderBridge: ReminderBridge? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        healthBridge = HealthLink(this, flutterEngine.dartExecutor.binaryMessenger)
        reminderBridge = ReminderBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        watchBridge = WatchLink(this, flutterEngine.dartExecutor.binaryMessenger)
        // The phone lies on the bench: the screen stays on while one trains.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "magnesia/screen").setMethodCallHandler { call, result ->
            if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            result.success(null)
        }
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
        watchBridge?.close()
        reminderBridge?.close()
        super.onDestroy()
    }
}
