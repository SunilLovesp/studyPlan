package com.example.study_planner

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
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
        const val FIRST_BRING_BACK_DELAY_MS = 300L
        const val BRING_BACK_INTERVAL_MS = 1500L
    }
}
