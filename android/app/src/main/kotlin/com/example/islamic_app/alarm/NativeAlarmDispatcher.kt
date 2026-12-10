package com.example.islamic_app.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import org.json.JSONObject

object NativeAlarmDispatcher {
    private const val TAG = "NativeAlarmDispatcher"

    fun schedulePre(
        context: Context,
        am: AlarmManager,
        id: Int,
        atMs: Long,
        key: String,
        titleAr: String,
        titleEn: String,
        lang: String,
        preOffsetMin: Int = 5,
        preTone: String = "prayer_voice",
        rawSound: String = "pre_adhan_chime",
    ) {
        val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
            action = PrayerAlarmReceiver.ACTION_PRE_PRAYER
            putExtra("alarmId", id)
            putExtra("prayerKey", key)
            putExtra("titleAr", titleAr)
            putExtra("titleEn", titleEn)
            putExtra("languageCode", lang)
            putExtra("preOffsetMinutes", preOffsetMin)
            putExtra("preTone", preTone)
            putExtra("rawSound", rawSound)
        }
        scheduleExactOrFallback(context, am, id, atMs, intent, useAlarmClock = false)
    }

    fun scheduleAdhan(
        context: Context,
        am: AlarmManager,
        id: Int,
        atMs: Long,
        key: String,
        titleAr: String,
        titleEn: String,
        rawSound: String,
        lockscreen: Boolean,
        lang: String,
        payload: JSONObject,
        hijriAr: String,
        hijriEn: String,
    ) {
        val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
            action = PrayerAlarmReceiver.ACTION_ADHAN
            putExtra("alarmId", id)
            putExtra("prayerKey", key)
            putExtra("titleAr", titleAr)
            putExtra("titleEn", titleEn)
            putExtra("prayerTimeMillis", atMs)
            putExtra("rawSound", rawSound)
            putExtra("lockscreenEnabled", lockscreen)
            putExtra("languageCode", lang)
            putExtra("muezzinNameAr", payload.optString("muezzinNameAr", "أذان الحرم المكي"))
            putExtra("muezzinNameEn", payload.optString("muezzinNameEn", "Makkah Sanctuary"))
            putExtra("muezzinLocation", payload.optString("muezzinLocation", ""))
            putExtra("hijriDateAr", hijriAr)
            putExtra("hijriDateEn", hijriEn)
            putExtra("cityAr", payload.optString("cityAr", ""))
            putExtra("cityEn", payload.optString("cityEn", ""))
        }
        scheduleExactOrFallback(context, am, id, atMs, intent, useAlarmClock = true)
    }

    fun scheduleAzkarTrigger(
        context: Context,
        am: AlarmManager,
        id: Int,
        categoryId: String,
        lang: String,
        atMs: Long,
    ) {
        val intent = Intent(context, AzkarAlarmReceiver::class.java).apply {
            action = AzkarAlarmReceiver.ACTION_AZKAR_REMINDER
            putExtra("alarmId", id)
            putExtra("categoryId", categoryId)
            putExtra("languageCode", lang)
        }
        scheduleExactOrFallback(context, am, id, atMs, intent, useAlarmClock = false)
    }

    fun schedulePostCheckin(
        context: Context,
        am: AlarmManager,
        id: Int,
        atMs: Long,
        key: String,
        prayerIndex: Int,
        dateKey: String,
        titleAr: String,
        titleEn: String,
        lang: String,
        delayMin: Int,
        snoozeMin: Int,
        silent: Boolean,
        nextPrayerAtMs: Long,
        isSnoozed: Boolean = false,
    ) {
        val intent = Intent(context, PostPrayerCheckinReceiver::class.java).apply {
            action = PostPrayerCheckinReceiver.ACTION_POST_CHECKIN
            putExtra("alarmId", id)
            putExtra("prayerKey", key)
            putExtra("prayerIndex", prayerIndex)
            putExtra("dateKey", dateKey)
            putExtra("titleAr", titleAr)
            putExtra("titleEn", titleEn)
            putExtra("languageCode", lang)
            putExtra("delayMinutes", delayMin)
            putExtra("snoozeMinutes", snoozeMin)
            putExtra("silent", silent)
            putExtra("nextPrayerAtMillis", nextPrayerAtMs)
            putExtra("isSnoozed", isSnoozed)
        }
        scheduleExactOrFallback(context, am, id, atMs, intent, useAlarmClock = false)
    }

    fun cancelReceiver(
        context: Context,
        am: AlarmManager,
        id: Int,
        cls: Class<*>,
        actionStr: String,
    ) {
        val intent = Intent(context, cls).apply { action = actionStr }
        val pi = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pi != null) {
            am.cancel(pi)
            pi.cancel()
        }
    }

    internal fun scheduleExactOrFallback(
        context: Context,
        am: AlarmManager,
        reqCode: Int,
        atMs: Long,
        intent: Intent,
        useAlarmClock: Boolean,
    ) {
        val pending = PendingIntent.getBroadcast(
            context,
            reqCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            am.canScheduleExactAlarms()
        } else {
            true
        }
        if (canExact) {
            try {
                if (useAlarmClock) {
                    val showIntent = PendingIntent.getActivity(
                        context,
                        reqCode + 5000,
                        Intent(context, SanctuaryLockActivity::class.java).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            putExtra(SanctuaryLockActivity.EXTRA_MODE, SanctuaryLockActivity.MODE_ADHAN)
                            putExtras(intent)
                        },
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    )
                    am.setAlarmClock(AlarmManager.AlarmClockInfo(atMs, showIntent), pending)
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMs, pending)
                }
                return
            } catch (e: SecurityException) {
                Log.w(TAG, "Exact alarm permission revoked; falling back to inexact: ${e.message}")
            }
        }
        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMs, pending)
    }
}
