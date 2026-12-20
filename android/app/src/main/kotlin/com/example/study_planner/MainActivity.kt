package com.example.study_planner

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** True while a locked focus session is running. */
    private var lockActive = false
    private val handler = Handler(Looper.getMainLooper())

    /** Result of an open system sound picker, answered in onActivityResult. */
    private var pendingTonePick: MethodChannel.Result? = null
    private var previewRingtone: Ringtone? = null
    private val stopPreview = Runnable { stopTonePreview() }

    /**
     * If the user escapes the pinned screen during a session (e.g. unpins and
     * presses Home), keep bringing Studyflow back to the front until it is
     * visible again.
     */
    private val bringBack = object : Runnable {
        override fun run() {
            if (!lockActive) return
            val power = getSystemService(Context.POWER_SERVICE) as PowerManager
            if (power.isInteractive) {
                startActivity(
                    Intent(this@MainActivity, MainActivity::class.java).addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP,
                    ),
                )
            }
            handler.postDelayed(this, BRING_BACK_INTERVAL_MS)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PHONE_LOCK_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "prepare" -> {
                        if (canBringAppBack()) {
                            result.success(null)
                        } else {
                            openOverlaySettings()
                            result.error(
                                "overlay_permission",
                                "Turn on “Display over other apps” for Studyflow, " +
                                    "then come back and tap Lock again. This lets " +
                                    "Studyflow pull you back if you try to leave " +
                                    "during a focus session.",
                                null,
                            )
                        }
                    }
                    "start" -> result.success(startPhoneLock())
                    "stop" -> {
                        stopPhoneLock()
                        result.success(null)
                    }
                    "isLocked" -> result.success(isPhoneLocked())
                    // Pinning ends with the process, so there is nothing to
                    // restore after a restart.
                    "activeSession" -> result.success(null)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SOUNDS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickTone" -> pickTone(
                        call.argument<String>("currentUri"),
                        call.argument<Boolean>("currentIsSilent") ?: false,
                        call.argument<String>("title") ?: "Choose a sound",
                        result,
                    )
                    "preview" -> {
                        previewTone(
                            call.argument<String>("uri"),
                            call.argument<Int>("maxMs")?.toLong() ?: PREVIEW_LENGTH_MS,
                            call.argument<Boolean>("alarm") ?: true,
                        )
                        result.success(null)
                    }
                    "stopPreview" -> {
                        stopTonePreview()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Opens Android's built-in sound picker (alarms, ringtones and
     * notification sounds, plus "Silent"). Returns {uri, title}; uri is null
     * for Silent. Returns null if the user backs out.
     */
    private fun pickTone(
        currentUri: String?,
        currentIsSilent: Boolean,
        title: String,
        result: MethodChannel.Result,
    ) {
        pendingTonePick?.success(null)
        pendingTonePick = result
        val existing: Uri? = when {
            currentIsSilent -> null
            currentUri != null -> Uri.parse(currentUri)
            else -> Settings.System.DEFAULT_ALARM_ALERT_URI
        }
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
            putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALL)
            putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, title)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, true)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
            putExtra(
                RingtoneManager.EXTRA_RINGTONE_DEFAULT_URI,
                Settings.System.DEFAULT_ALARM_ALERT_URI,
            )
            putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, existing)
        }
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, PICK_TONE_REQUEST)
        } catch (error: Exception) {
            pendingTonePick = null
            result.error("no_picker", "This device has no sound picker.", null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_TONE_REQUEST) return
        val result = pendingTonePick ?: return
        pendingTonePick = null
        if (resultCode != RESULT_OK || data == null) {
            result.success(null)
            return
        }
        val uri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
        }
        result.success(
            mapOf(
                "uri" to uri?.toString(),
                "title" to (uri?.let { toneTitle(it) } ?: "Silent"),
            ),
        )
    }

    private fun toneTitle(uri: Uri): String {
        if (uri == Settings.System.DEFAULT_ALARM_ALERT_URI) return "Default alarm sound"
        if (uri == Settings.System.DEFAULT_NOTIFICATION_URI) return "Default notification sound"
        if (uri == Settings.System.DEFAULT_RINGTONE_URI) return "Default ringtone"
        return try {
            RingtoneManager.getRingtone(this, uri)?.getTitle(this) ?: "Custom sound"
        } catch (_: Exception) {
            "Custom sound"
        }
    }

    /**
     * Plays [uri] for up to [maxMs]: at alarm volume for previews, or as a
     * normal notification sound for short in-app beeps.
     */
    private fun previewTone(uri: String?, maxMs: Long, alarmVolume: Boolean) {
        stopTonePreview()
        if (uri == null) return
        val ringtone = try {
            RingtoneManager.getRingtone(this, Uri.parse(uri))
        } catch (_: Exception) {
            null
        } ?: return
        ringtone.audioAttributes = AudioAttributes.Builder()
            .setUsage(
                if (alarmVolume) AudioAttributes.USAGE_ALARM
                else AudioAttributes.USAGE_NOTIFICATION,
            )
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        ringtone.play()
        previewRingtone = ringtone
        handler.postDelayed(stopPreview, maxMs)
    }

    private fun stopTonePreview() {
        handler.removeCallbacks(stopPreview)
        previewRingtone?.stop()
        previewRingtone = null
    }

    override fun onStart() {
        super.onStart()
        handler.removeCallbacks(bringBack)
    }

    override fun onStop() {
        super.onStop()
        if (lockActive) {
            handler.removeCallbacks(bringBack)
            handler.postDelayed(bringBack, FIRST_BRING_BACK_DELAY_MS)
        }
    }

    override fun onDestroy() {
        handler.removeCallbacks(bringBack)
        stopTonePreview()
        super.onDestroy()
    }

    /**
     * Pins the app to the screen so Home, Recents and other apps are
     * unavailable until the focus session ends. Without device-owner rights
     * Android shows a "Screen pinned" notice the first time.
     */
    private fun startPhoneLock(): Boolean {
        lockActive = true
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        return try {
            startLockTask()
            true
        } catch (error: Exception) {
            false
        }
    }

    private fun stopPhoneLock() {
        lockActive = false
        handler.removeCallbacks(bringBack)
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        try {
            if (isPhoneLocked()) stopLockTask()
        } catch (_: Exception) {
            // Already unpinned by the user.
        }
    }

    private fun isPhoneLocked(): Boolean {
        val manager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            manager.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
        } else {
            @Suppress("DEPRECATION")
            manager.isInLockTaskMode
        }
    }

    /**
     * Android 10+ blocks background apps from opening activities unless they
     * may draw over other apps.
     */
    private fun canBringAppBack(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || Settings.canDrawOverlays(this)

    private fun openOverlaySettings() {
        try {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName"),
                ),
            )
        } catch (_: Exception) {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
        }
    }

    private companion object {
        const val PHONE_LOCK_CHANNEL = "studyflow/phone_lock"
        const val SOUNDS_CHANNEL = "studyflow/sounds"
        const val PICK_TONE_REQUEST = 4207
        const val PREVIEW_LENGTH_MS = 5000L
        const val FIRST_BRING_BACK_DELAY_MS = 300L
        const val BRING_BACK_INTERVAL_MS = 1500L
    }
}
