package com.example.islamic_app.alarm

import android.app.AlarmManager
import android.content.Context
import org.json.JSONObject
import java.util.Calendar

object NativeAlarmScheduler {
    private const val WINDOW_DAYS = 14
    private const val TRIGGER_BUFFER_MS = 5_000L

    fun syncAndSchedulePrayers(context: Context, payload: JSONObject) {
        if (payload.has("calendarDays") || NativeCalendarCache.hasCoordinates(payload)) {
            NativeCalendarCache.saveCalendarPayload(context, payload)
            NativeScheduleStore.clearPrayerPayload(context)
        } else {
            NativeScheduleStore.savePrayerPayload(context, payload.toString())
        }
        schedulePrayersFromPayload(context, payload)
        val enabled = payload.optBoolean("adhanEnabled", false) ||
            payload.optBoolean("preAlertEnabled", false)
        if (enabled) NativeAlarmReplenisher.ensureMaintenanceScheduled(context)
    }

    fun schedulePrayersFromPayload(context: Context, payload: JSONObject) {
        cancelAllPrayerAlarms(context, clearCoverage = false)
        val adhanEnabled = payload.optBoolean("adhanEnabled", false)
        val preEnabled = payload.optBoolean("preAlertEnabled", false)
        val cachedUntil = NativeCalendarCache.computeLastCachedMillis(payload)
        if (!adhanEnabled && !preEnabled) {
            NativeScheduleStore.saveCoverageTimestamps(context, 0L, cachedUntil)
            return
        }

        val now = System.currentTimeMillis()
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val rollingDays = NativeCalendarCache.extractWindowDays(payload, WINDOW_DAYS)
        val maxScheduled = if (rollingDays.isNotEmpty()) {
            scheduleRollingWindow(context, alarmManager, payload, rollingDays, adhanEnabled, preEnabled, now)
        } else {
            scheduleLegacyEntries(context, alarmManager, payload, adhanEnabled, preEnabled, now)
        }
        NativeScheduleStore.saveCoverageTimestamps(context, maxScheduled, cachedUntil)
    }

    private fun scheduleRollingWindow(
        context: Context,
        alarmManager: AlarmManager,
        payload: JSONObject,
        days: List<ScheduledDayEntry>,
        adhanEnabled: Boolean,
        preEnabled: Boolean,
        now: Long,
    ): Long {
        val lockscreen = payload.optBoolean("lockscreenEnabled", true)
        val lang = payload.optString("languageCode", "ar")
        val regularSound = payload.optString("regularRawSound", "al_harram_regular")
        val fajrSound = payload.optString("fajrRawSound", "al_harram_fajr")
        val preOffsetMin = payload.optInt("preAlertOffsetMinutes", 5).coerceAtLeast(1)
        val preTone = payload.optString("preAlertTone", "prayer_voice")
        val preOffsetMs = preOffsetMin * 60_000L
        var maxScheduled = 0L

        days.forEachIndexed { dayIndex, day ->
            day.prayerMillis.forEachIndexed { pIdx, adhanAt ->
                val (key, titleAr, titleEn) = NativeCalendarCache.PRAYER_META[pIdx]
                val preAt = adhanAt - preOffsetMs
                if (preEnabled && preAt > now + TRIGGER_BUFFER_MS) {
                    val preRaw = NotificationChannelRegistry.resolvePreRawSound(preTone, key)
                    NativeAlarmDispatcher.schedulePre(
                        context, alarmManager, 1000 + dayIndex * 10 + pIdx, preAt, key, titleAr, titleEn, lang,
                        preOffsetMin = preOffsetMin, preTone = preTone, rawSound = preRaw,
                    )
                    if (preAt > maxScheduled) maxScheduled = preAt
                }
                if (adhanEnabled && adhanAt > now + TRIGGER_BUFFER_MS) {
                    val sound = if (key == "fajr") fajrSound else regularSound
                    NativeAlarmDispatcher.scheduleAdhan(
                        context, alarmManager, 2000 + dayIndex * 10 + pIdx, adhanAt, key, titleAr, titleEn,
                        sound, lockscreen, lang, payload, day.hijriAr, day.hijriEn,
                    )
                    if (adhanAt > maxScheduled) maxScheduled = adhanAt
                }
            }
        }
        return maxScheduled
    }

    private fun scheduleLegacyEntries(
        context: Context,
        alarmManager: AlarmManager,
        payload: JSONObject,
        adhanEnabled: Boolean,
        preEnabled: Boolean,
        now: Long,
    ): Long {
        val entries = payload.optJSONArray("entries") ?: return 0L
        val lockscreen = payload.optBoolean("lockscreenEnabled", true)
        val lang = payload.optString("languageCode", "ar")
        val preOffsetMin = payload.optInt("preAlertOffsetMinutes", 5).coerceAtLeast(1)
        val preTone = payload.optString("preAlertTone", "prayer_voice")
        var maxScheduled = 0L
        for (i in 0 until entries.length()) {
            val item = entries.optJSONObject(i) ?: continue
            val key = item.optString("prayerKey")
            val titleAr = item.optString("titleAr")
            val titleEn = item.optString("titleEn")
            val preAt = item.optLong("preAtMillis")
            val adhanAt = item.optLong("adhanAtMillis")
            if (preEnabled && preAt > now + TRIGGER_BUFFER_MS) {
                val preRaw = item.optString(
                    "preRawSound",
                    NotificationChannelRegistry.resolvePreRawSound(preTone, key),
                )
                NativeAlarmDispatcher.schedulePre(
                    context, alarmManager, item.optInt("preId"), preAt, key, titleAr, titleEn, lang,
                    preOffsetMin = preOffsetMin, preTone = preTone, rawSound = preRaw,
                )
                if (preAt > maxScheduled) maxScheduled = preAt
            }
            if (adhanEnabled && adhanAt > now + TRIGGER_BUFFER_MS) {
                NativeAlarmDispatcher.scheduleAdhan(
                    context, alarmManager, item.optInt("adhanId"), adhanAt, key, titleAr, titleEn,
                    item.optString("rawSound", "al_harram_regular"), lockscreen, lang, payload,
                    item.optString("hijriDateAr", ""), item.optString("hijriDateEn", ""),
                )
                if (adhanAt > maxScheduled) maxScheduled = adhanAt
            }
        }
        return maxScheduled
    }

    fun syncAndScheduleAzkar(context: Context, payload: JSONObject) {
        NativeScheduleStore.saveAzkarPayload(context, payload.toString())
        scheduleAzkarFromPayload(context, payload)
        if (payload.optBoolean("enabled", false)) {
            NativeAlarmReplenisher.ensureMaintenanceScheduled(context)
        }
    }

    fun scheduleAzkarFromPayload(context: Context, payload: JSONObject) {
        cancelAllAzkarAlarms(context)
        if (!payload.optBoolean("enabled", false)) return
        val lang = payload.optString("languageCode", "ar")
        val now = System.currentTimeMillis()
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        if (payload.has("morningHour") && payload.has("eveningHour")) {
            val mH = payload.optInt("morningHour", 7)
            val mM = payload.optInt("morningMinute", 0)
            val eH = payload.optInt("eveningHour", 17)
            val eM = payload.optInt("eveningMinute", 0)
            for (d in 0 until WINDOW_DAYS) {
                val base = Calendar.getInstance().apply {
                    add(Calendar.DAY_OF_YEAR, d); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
                }
                val morningAt = (base.clone() as Calendar).apply { set(Calendar.HOUR_OF_DAY, mH); set(Calendar.MINUTE, mM) }.timeInMillis
                val eveningAt = (base.clone() as Calendar).apply { set(Calendar.HOUR_OF_DAY, eH); set(Calendar.MINUTE, eM) }.timeInMillis
                if (morningAt > now + TRIGGER_BUFFER_MS) {
                    NativeAlarmDispatcher.scheduleAzkarTrigger(context, alarmManager, 3000 + d * 2, "morning", lang, morningAt)
                }
                if (eveningAt > now + TRIGGER_BUFFER_MS) {
                    NativeAlarmDispatcher.scheduleAzkarTrigger(context, alarmManager, 3000 + d * 2 + 1, "evening", lang, eveningAt)
                }
            }
            return
        }

        val triggers = payload.optJSONArray("triggers") ?: return
        for (i in 0 until triggers.length()) {
            val t = triggers.optJSONObject(i) ?: continue
            val at = t.optLong("atMillis")
            if (at > now + TRIGGER_BUFFER_MS) {
                NativeAlarmDispatcher.scheduleAzkarTrigger(
                    context, alarmManager, t.optInt("id"), t.optString("categoryId", "morning"), lang, at,
                )
            }
        }
    }

    fun scheduleAzkarSnooze(context: Context, categoryId: String, lang: String) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        NativeAlarmDispatcher.scheduleAzkarTrigger(
            context, alarmManager, 3999, categoryId, lang, System.currentTimeMillis() + 30 * 60_000L,
        )
    }

    fun cancelAllPrayerAlarms(context: Context, clearCoverage: Boolean = true) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (d in 0 until WINDOW_DAYS) {
            for (i in 0 until 5) {
                NativeAlarmDispatcher.cancelReceiver(context, alarmManager, 1000 + d * 10 + i, PrayerAlarmReceiver::class.java, PrayerAlarmReceiver.ACTION_PRE_PRAYER)
                NativeAlarmDispatcher.cancelReceiver(context, alarmManager, 2000 + d * 10 + i, PrayerAlarmReceiver::class.java, PrayerAlarmReceiver.ACTION_ADHAN)
            }
        }
        if (clearCoverage) {
            NativeCalendarCache.clearCalendarPayload(context)
            NativeScheduleStore.clearPrayerPayload(context)
            NativeScheduleStore.saveCoverageTimestamps(context, 0L, 0L)
            val azkarEnabled = NativeScheduleStore.loadAzkarPayload(context)?.optBoolean("enabled", false) ?: false
            if (!azkarEnabled) NativeAlarmReplenisher.cancelMaintenance(context)
        }
    }

    fun cancelAllAzkarAlarms(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (id in 3000..3040) {
            NativeAlarmDispatcher.cancelReceiver(context, alarmManager, id, AzkarAlarmReceiver::class.java, AzkarAlarmReceiver.ACTION_AZKAR_REMINDER)
        }
        NativeAlarmDispatcher.cancelReceiver(context, alarmManager, 3999, AzkarAlarmReceiver::class.java, AzkarAlarmReceiver.ACTION_AZKAR_REMINDER)
    }
}
