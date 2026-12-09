package com.example.islamic_app.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.example.islamic_app.MainActivity
import com.example.islamic_app.R
import org.json.JSONObject
import java.util.Calendar

class SalawatAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_SALAWAT = "com.example.islamic_app.action.ALARM_SALAWAT"
        const val ACTION_MARK_SALAWAT = "com.example.islamic_app.action.MARK_SALAWAT"
        const val REQUEST_CODE = 5900
        private const val NOTIF_ID = 5901
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_MARK_SALAWAT) {
            NativeScheduleStore.incrementSalawatCount(context)
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
            nm.cancel(NOTIF_ID)
            return
        }

        val payload = NativeScheduleStore.loadSalawatPayload(context) ?: return
        if (!payload.optBoolean("enabled", false)) return

        if (!AdhanForegroundService.isPlaying) {
            showSalawatNotification(context, payload)
        }
        SalawatSchedulerHelper.scheduleNextFromPayload(context, payload)
    }

    private fun showSalawatNotification(context: Context, payload: JSONObject) {
        val lang = payload.optString("languageCode", "ar")
        val isAr = lang == "ar"
        val soundMode = payload.optString("soundMode", "voice")
        val rawSound = payload.optString("rawSound", "salawat_voice")
        val silent = soundMode == "silent" || rawSound.isBlank()
        val channelId = if (silent) "zad_salawat_silent_v1" else "zad_salawat_${rawSound}_v1"
        val channelName = if (isAr) "تذكير: صلِّ على محمد ﷺ" else "Salli ala Muhammad Reminder"

        val nm = NotificationChannelRegistry.ensureSoundChannel(
            context, channelId, channelName, rawSound, silent = silent,
        )

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("extra_route", "/tasbeeh")
        }
        val contentPending = PendingIntent.getActivity(
            context,
            NOTIF_ID,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(if (isAr) "صلِّ على محمد ﷺ" else "Salli ala Muhammad ﷺ")
            .setContentText(
                if (isAr) "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ"
                else "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ • Dhikr Reminder"
            )
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(contentPending)

        if (payload.optBoolean("quickActionEnabled", true)) {
            val markIntent = Intent(context, SalawatAlarmReceiver::class.java).apply {
                action = ACTION_MARK_SALAWAT
            }
            val markPending = PendingIntent.getBroadcast(
                context,
                NOTIF_ID + 1,
                markIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            builder.addAction(
                0,
                if (isAr) "صلّيت عليه ﷺ ✓" else "Prayed on him ﷺ ✓",
                markPending,
            )
        }

        nm.notify(NOTIF_ID, builder.build())
    }
}

object SalawatSchedulerHelper {
    fun syncAndSchedule(context: Context, payload: JSONObject) {
        NativeScheduleStore.saveSalawatPayload(context, payload.toString())
        if (!payload.optBoolean("enabled", false)) {
            cancel(context)
            return
        }
        scheduleNextFromPayload(context, payload)
        NativeAlarmReplenisher.ensureMaintenanceScheduled(context)
    }

    fun rescheduleIfActive(context: Context) {
        val payload = NativeScheduleStore.loadSalawatPayload(context) ?: return
        if (payload.optBoolean("enabled", false)) {
            scheduleNextFromPayload(context, payload)
        }
    }

    fun cancel(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        NativeAlarmDispatcher.cancelReceiver(
            context, am, SalawatAlarmReceiver.REQUEST_CODE,
            SalawatAlarmReceiver::class.java, SalawatAlarmReceiver.ACTION_SALAWAT,
        )
    }

    fun scheduleNextFromPayload(context: Context, payload: JSONObject) {
        val nowMs = System.currentTimeMillis()
        val interval = payload.optInt("intervalMinutes", 60).coerceIn(5, 720)
        val quietOn = payload.optBoolean("quietEnabled", true)
        val qStart = payload.optInt("quietStartMinutes", 23 * 60)
        val qEnd = payload.optInt("quietEndMinutes", 5 * 60)
        val nextAt = computeNextMillis(nowMs, interval, quietOn, qStart, qEnd)

        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, SalawatAlarmReceiver::class.java).apply {
            action = SalawatAlarmReceiver.ACTION_SALAWAT
        }
        val pi = PendingIntent.getBroadcast(
            context,
            SalawatAlarmReceiver.REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAt, pi)
    }

    private fun computeNextMillis(
        fromMs: Long,
        intervalMin: Int,
        quietEnabled: Boolean,
        qStartMin: Int,
        qEndMin: Int,
    ): Long {
        val candidateMs = fromMs + intervalMin * 60_000L
        if (!quietEnabled || qStartMin == qEndMin) return candidateMs

        val cal = Calendar.getInstance().apply { timeInMillis = candidateMs }
        val minOfDay = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val inQuiet = if (qStartMin < qEndMin) {
            minOfDay in qStartMin until qEndMin
        } else {
            minOfDay >= qStartMin || minOfDay < qEndMin
        }
        if (!inQuiet) return candidateMs

        val resumeCal = (cal.clone() as Calendar).apply {
            set(Calendar.HOUR_OF_DAY, (qEndMin % 1440) / 60)
            set(Calendar.MINUTE, (qEndMin % 1440) % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= candidateMs) add(Calendar.DAY_OF_YEAR, 1)
            add(Calendar.MINUTE, 1)
        }
        return resumeCal.timeInMillis
    }
}
