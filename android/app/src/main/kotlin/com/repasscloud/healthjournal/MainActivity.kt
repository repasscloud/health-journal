package com.repasscloud.healthjournal

import android.Manifest
import android.app.ActivityManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private val documents = JournalDocuments(this)
    private val biometrics = JournalBiometrics(this)

    override fun onStop() {
        biometrics.cancel()
        super.onStop()
    }

    @Deprecated("Deprecated in the Android Activity API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!documents.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    private var notificationRequest: MethodChannel.Result? = null

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4801) {
            notificationRequest?.success(JournalReminderReceiver.enabled(this))
            notificationRequest = null
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        if (BuildConfig.FLAVOR == "production") {
            documents.removeInterruptedShares()
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        super.onCreate(savedInstanceState)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        if (BuildConfig.FLAVOR == "production") {
            JournalReminderReceiver.onClockChanged = null
        }
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/device_time_zone").setMethodCallHandler { call, result ->
            if (call.method == "read") {
                result.success(TimeZone.getDefault().id)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/app_info").setMethodCallHandler { call, result ->
            if (call.method == "version") {
                result.success("Version ${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})")
            } else {
                result.notImplemented()
            }
        }
        // Fictional review uses volatile data. Do not register
        // storage/key plugins or the protected-directory channel for this flavor.
        if (BuildConfig.FLAVOR == "review") return
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/monotonic_clock").setMethodCallHandler { call, result ->
            if (call.method == "read") {
                // Neither value changes when the user sets the clock, so PIN
                // retry waits cannot be skipped by moving the time forward.
                val boot = Settings.Global.getInt(contentResolver, Settings.Global.BOOT_COUNT, -1)
                result.success(listOf(boot.toLong(), SystemClock.elapsedRealtime()))
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/biometrics").setMethodCallHandler { call, result ->
            biometrics.handle(call.method, result)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/app_reset").setMethodCallHandler { call, result ->
            if (call.method != "eraseAppData") {
                result.notImplemented()
            } else {
                try {
                    val manager = getSystemService(ActivityManager::class.java)
                    result.success(manager?.clearApplicationUserData() == true)
                } catch (_: SecurityException) {
                    result.success(false)
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/documents").setMethodCallHandler { call, result ->
            when (call.method) {
                "saveCsv" -> documents.saveCsv(call.arguments as? ByteArray, result)
                "savePdf" -> documents.savePdf(call.arguments as? ByteArray, result)
                "sharePdf" -> documents.sharePdf(call.arguments as? ByteArray, result)
                "saveBackup" -> documents.saveBackup(call.arguments as? ByteArray, result)
                "openBackup" -> documents.openBackup(result)
                else -> result.notImplemented()
            }
        }

        val reminders = MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/reminders")
        JournalReminderReceiver.onClockChanged = {
            reminders.invokeMethod("clockChanged", null)
        }
        reminders.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "enabled" -> result.success(JournalReminderReceiver.enabled(this))
                    "test" -> result.success(JournalReminderReceiver.test(this))
                    "replace" -> {
                        val times = call.arguments as? List<*> ?: emptyList<Any>()
                        JournalReminderReceiver.replace(this, times.mapNotNull { (it as? Number)?.toLong() })
                        result.success(null)
                    }
                    "request" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
                            result.success(JournalReminderReceiver.enabled(this))
                        } else if (notificationRequest != null) {
                            result.error("permission_pending", "A permission request is already open.", null)
                        } else {
                            notificationRequest = result
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 4801)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                if (notificationRequest == result) notificationRequest = null
                result.error("reminders_unavailable", "Reminders could not be updated.", null)
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "health_journal/private_store").setMethodCallHandler { call, result ->
            if (call.method != "prepare") {
                result.notImplemented()
            } else {
                val directory = File(noBackupFilesDir, "protected_journal")
                if ((directory.isDirectory || directory.mkdirs()) &&
                    directory.setReadable(false, false) &&
                    directory.setWritable(false, false) &&
                    directory.setExecutable(false, false) &&
                    directory.setReadable(true, true) &&
                    directory.setWritable(true, true) &&
                    directory.setExecutable(true, true)) {
                    result.success(directory.absolutePath)
                } else {
                    result.error("protected_storage_unavailable",
                        "Protected storage could not be prepared.", null)
                }
            }
        }
    }
}
