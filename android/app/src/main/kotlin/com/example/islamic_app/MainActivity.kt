package com.example.islamic_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import androidx.core.content.ContextCompat
import com.example.islamic_app.alarm.AdhanForegroundService
import com.example.islamic_app.alarm.NativeMethodChannelHandler
import com.example.islamic_app.alarm.NativeScheduleStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var nativeHandler: NativeMethodChannelHandler? = null
    private var adhanReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        intent?.getStringExtra("extra_route")?.takeIf { it.isNotEmpty() }?.let { route ->
            NativeScheduleStore.savePendingLaunchRoute(
                applicationContext,
                route,
                intent.getStringExtra("extra_args_json"),
            )
            intent.removeExtra("extra_route")
        }
        nativeHandler = NativeMethodChannelHandler(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
            activity = this,
        )
        registerAdhanStartedReceiver()
    }

    private fun registerAdhanStartedReceiver() {
        if (adhanReceiver != null) return
        val rx = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                nativeHandler?.notifyAdhanStarted()
            }
        }
        adhanReceiver = rx
        ContextCompat.registerReceiver(
            this,
            rx,
            IntentFilter(AdhanForegroundService.ACTION_STARTED_BROADCAST),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
    }

    override fun onDestroy() {
        adhanReceiver?.let { runCatching { unregisterReceiver(it) } }
        adhanReceiver = null
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = intent.getStringExtra("extra_route")
        val argsJson = intent.getStringExtra("extra_args_json")
        if (!route.isNullOrEmpty()) {
            nativeHandler?.dispatchOpenRoute(route, argsJson)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        nativeHandler?.onRequestPermissionsResult(requestCode, grantResults)
    }
}
