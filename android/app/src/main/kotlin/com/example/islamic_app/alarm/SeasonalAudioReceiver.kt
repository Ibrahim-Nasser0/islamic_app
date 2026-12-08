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

class SeasonalAudioReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_SEASONAL = "com.example.islamic_app.action.ALARM_SEASONAL"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (AdhanForegroundService.isPlaying) return
        val type = intent.getStringExtra("seasonalType") ?: "suhoor"
        val rawSound = intent.getStringExtra("rawSound") ?: "pre_adhan_chime"
        val lang = intent.getStringExtra("languageCode") ?: "ar"
        val offsetMin = intent.getIntExtra("offsetMin", 0)
        val notifId = intent.getIntExtra("alarmId", 6100)
        val isAr = lang == "ar"

        val isEid = type == "eid_fitr" || type == "eid_adha"
        val route = if (isEid) "/eid-mode" else "/ramadan-mode"
        val channelId = "zad_seasonal_${rawSound}_v1"
        val channelName = if (isAr) "تنبيهات رمضان والعيد الصوتية" else "Ramadan & Eid Audio Alerts"

        val nm = NotificationChannelRegistry.ensureSoundChannel(
            context, channelId, channelName, rawSound, silent = false,
        )

        val (title, body) = resolveCopy(type, isAr, offsetMin)
        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("extra_route", route)
        }
        val pi = PendingIntent.getActivity(
            context, notifId, openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val notif = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(pi)
            .build()
        nm.notify(notifId, notif)
    }

    private fun resolveCopy(type: String, isAr: Boolean, offsetMin: Int): Pair<String, String> = when (type) {
        "suhoor" -> if (isAr) {
            "وقت السحور • رمضان المبارك" to "بقي $offsetMin دقيقة على الفجر • تسحّروا فإن في السحور بركة"
        } else {
            "Suhoor Time • Ramadan" to "$offsetMin minutes until Fajr • Take your blessed Suhoor"
        }
        "tarawih" -> if (isAr) {
            "صلاة التراويح والقيام" to "تهيّأ لقيام الليل وتلاوة القرآن"
        } else {
            "Tarawih & Night Prayer" to "Prepare for Qiyam & Ramadan recitation"
        }
        "qadr" -> if (isAr) {
            "الثلث الأخير من الليل • ليلة $offsetMin رمضان" to "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي"
        } else {
            "Last Third of the Night • Night $offsetMin" to "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي"
        }
        else -> if (isAr) {
            "الله أكبر الله أكبر • صباح العيد" to "تكبيرات العيد وسنن صباح العيد المبارك"
        } else {
            "Allahu Akbar • Blessed Eid Morning" to "الله أكبر الله أكبر لا إله إلا الله • Open Eid Sunnahs & Takbeerat"
        }
    }
}

object SeasonalSchedulerHelper {
    fun syncAndSchedule(context: Context, payload: JSONObject) {
        NativeScheduleStore.saveSeasonalPayload(context, payload.toString())
        cancelAll(context)
        if (!payload.optBoolean("enabled", false)) return
        scheduleFromPayload(context, payload)
        NativeAlarmReplenisher.ensureMaintenanceScheduled(context)
    }

    fun rescheduleIfActive(context: Context) {
        val payload = NativeScheduleStore.loadSeasonalPayload(context) ?: return
        if (payload.optBoolean("enabled", false)) {
            scheduleFromPayload(context, payload)
        }
    }

    private fun scheduleFromPayload(context: Context, payload: JSONObject) {
        val events = payload.optJSONArray("events") ?: return
        val lang = payload.optString("languageCode", "ar")
        val now = System.currentTimeMillis()
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until events.length()) {
            val ev = events.optJSONObject(i) ?: continue
            val at = ev.optLong("atMillis", 0L)
            if (at <= now + 5_000L) continue
            val id = ev.optInt("id", 6100 + i)
            val intent = Intent(context, SeasonalAudioReceiver::class.java).apply {
                action = SeasonalAudioReceiver.ACTION_SEASONAL
                putExtra("alarmId", id)
                putExtra("seasonalType", ev.optString("type", "suhoor"))
                putExtra("rawSound", ev.optString("rawSound", "pre_adhan_chime"))
                putExtra("offsetMin", ev.optInt("offsetMin", 0))
                putExtra("languageCode", lang)
            }
            NativeAlarmDispatcher.scheduleExactOrFallback(context, am, id, at, intent, useAlarmClock = false)
        }
    }

    fun cancelAll(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (d in 0..14) {
            for (base in intArrayOf(6100, 6200, 6300, 6400)) {
                NativeAlarmDispatcher.cancelReceiver(
                    context, am, base + d,
                    SeasonalAudioReceiver::class.java, SeasonalAudioReceiver.ACTION_SEASONAL,
                )
            }
        }
    }
}
