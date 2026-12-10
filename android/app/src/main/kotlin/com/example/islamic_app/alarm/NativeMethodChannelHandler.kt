package com.example.islamic_app.alarm

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.lang.ref.WeakReference

class NativeMethodChannelHandler(
    private val context: Context,
    messenger: BinaryMessenger,
    activity: Activity? = null,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val activityRef = WeakReference(activity)
    private var pendingNotifResult: MethodChannel.Result? = null

    companion object {
        const val CHANNEL_NAME = "com.example.islamic_app/native_alarms"
        private const val REQ_POST_NOTIFICATIONS = 9401
    }

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispatchOpenRoute(route: String, argsJson: String?) {
        val argsMap = if (argsJson != null) {
            runCatching {
                val obj = JSONObject(argsJson)
                val map = mutableMapOf<String, Any?>()
                val keys = obj.keys()
                while (keys.hasNext()) {
                    val k = keys.next()
                    map[k] = obj.opt(k)
                }
                map
            }.getOrNull()
        } else {
            null
        }
        channel.invokeMethod("openRoute", mapOf("route" to route, "args" to argsMap))
    }

    fun notifyAdhanStarted() {
        channel.invokeMethod("adhanStarted", null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "syncPrayerSchedule" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.success(false)
                    return
                }
                NativeAlarmScheduler.syncAndSchedulePrayers(context, JSONObject(args))
                result.success(true)
            }
            "syncAzkarSchedule" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.success(false)
                    return
                }
                NativeAlarmScheduler.syncAndScheduleAzkar(context, JSONObject(args))
                result.success(true)
            }
            "syncSalawatSchedule" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.success(false)
                    return
                }
                SalawatSchedulerHelper.syncAndSchedule(context, JSONObject(args))
                result.success(true)
            }
            "syncSeasonalAudioSchedule" -> {
                val args = call.arguments as? Map<*, *>
                if (args == null) {
                    result.success(false)
                    return
                }
                SeasonalSchedulerHelper.syncAndSchedule(context, JSONObject(args))
                result.success(true)
            }
            "consumeSalawatCount" -> {
                result.success(NativeScheduleStore.consumeSalawatCount(context))
            }
            "consumePrayerCheckins" -> {
                result.success(NativeScheduleStore.consumePrayerCheckins(context))
            }
            "setPostPrayerSuppressed" -> {
                val args = call.arguments as? Map<*, *>
                val dateKey = args?.get("dateKey") as? String
                val prayerKey = args?.get("prayerKey") as? String
                val suppressed = args?.get("suppressed") as? Boolean ?: true
                if (dateKey != null && prayerKey != null) {
                    NativeScheduleStore.setPrayerSuppressed(context, dateKey, prayerKey, suppressed)
                    if (suppressed) {
                        val pIdx = listOf("fajr", "dhuhr", "asr", "maghrib", "isha").indexOf(prayerKey)
                        if (pIdx >= 0) {
                            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
                            nm.cancel(PostPrayerCheckinReceiver.BASE_ALARM_ID + pIdx)
                            nm.cancel(PostPrayerCheckinReceiver.BASE_SNOOZE_ID + pIdx)
                        }
                    }
                }
                result.success(null)
            }
            "cancelPrayerAlarms" -> {
                NativeAlarmScheduler.cancelAllPrayerAlarms(context)
                result.success(null)
            }
            "cancelAzkarAlarms" -> {
                NativeScheduleStore.clearAzkarPayload(context)
                NativeAlarmScheduler.cancelAllAzkarAlarms(context)
                if (NativeScheduleStore.getScheduledUntilMillis(context) <= 0L) {
                    NativeAlarmReplenisher.cancelMaintenance(context)
                }
                result.success(null)
            }
            "consumePendingLaunchRoute" -> {
                result.success(NativeScheduleStore.consumePendingLaunchRoute(context))
            }
            "consumeDhikrUpdates" -> {
                result.success(NativeScheduleStore.consumeDhikrUpdates(context))
            }
            "checkReliability" -> {
                result.success(NativeSettingsHelper.checkReliability(context))
            }
            "getAlarmCoverage" -> {
                result.success(NativeCalendarCache.computeCoverage(context))
            }
            "requestNotificationPermission" -> {
                handleRequestNotificationPermission(result)
            }
            "openBatterySettings" -> {
                NativeSettingsHelper.openBatterySettings(context)
                result.success(null)
            }
            "openNotificationSettings" -> {
                NativeSettingsHelper.openNotificationSettings(context)
                result.success(null)
            }
            "openExactAlarmSettings" -> {
                NativeSettingsHelper.openExactAlarmSettings(context)
                result.success(null)
            }
            "openFullScreenIntentSettings" -> {
                NativeSettingsHelper.openFullScreenIntentSettings(context)
                result.success(null)
            }
            "previewNativeAdhan" -> {
                val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                NativePreviewLauncher.triggerPreviewAdhan(context, JSONObject(args))
                result.success(null)
            }
            "previewNativeAzkar" -> {
                val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
                NativePreviewLauncher.triggerPreviewAzkar(context, JSONObject(args))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun handleRequestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        val granted = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(true)
            return
        }
        val act = activityRef.get()
        if (act == null || act.isFinishing || act.isDestroyed) {
            result.success(false)
            return
        }
        pendingNotifResult?.success(false)
        pendingNotifResult = result
        ActivityCompat.requestPermissions(
            act,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQ_POST_NOTIFICATIONS,
        )
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != REQ_POST_NOTIFICATIONS) return
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingNotifResult?.success(granted)
        pendingNotifResult = null
    }
}
