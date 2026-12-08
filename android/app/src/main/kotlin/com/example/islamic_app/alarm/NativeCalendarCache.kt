package com.example.islamic_app.alarm

import android.content.Context
import android.util.Log
import com.batoulapps.adhan2.CalculationMethod
import com.batoulapps.adhan2.CalculationParameters
import com.batoulapps.adhan2.Coordinates
import com.batoulapps.adhan2.Madhab
import com.batoulapps.adhan2.PrayerTimes
import com.batoulapps.adhan2.data.DateComponents
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

data class ScheduledDayEntry(
    val dateKey: String,
    val hijriAr: String,
    val hijriEn: String,
    val prayerMillis: List<Long>,
)

object NativeCalendarCache {
    private const val TAG = "NativeCalendarCache"
    private const val CACHE_FILE_NAME = "prayer_calendar_cache_v1.json"
    private const val DAY_MILLIS = 86_400_000L

    val PRAYER_META = listOf(
        Triple("fajr", "الفجر", "Fajr"),
        Triple("dhuhr", "الظهر", "Dhuhr"),
        Triple("asr", "العصر", "Asr"),
        Triple("maghrib", "المغرب", "Maghrib"),
        Triple("isha", "العشاء", "Isha"),
    )

    fun saveCalendarPayload(context: Context, payload: JSONObject) {
        try {
            val dir = context.filesDir
            val target = File(dir, CACHE_FILE_NAME)
            val tmp = File(dir, "$CACHE_FILE_NAME.tmp")
            tmp.writeText(payload.toString(), Charsets.UTF_8)
            if (!tmp.renameTo(target)) {
                target.writeText(payload.toString(), Charsets.UTF_8)
                tmp.delete()
            }
        } catch (e: Exception) {
            Log.w(TAG, "Failed saving calendar cache: ${e.message}")
        }
    }

    fun loadCalendarPayload(context: Context): JSONObject? {
        return try {
            val file = File(context.filesDir, CACHE_FILE_NAME)
            if (!file.exists()) return null
            JSONObject(file.readText(Charsets.UTF_8))
        } catch (e: Exception) {
            Log.w(TAG, "Failed loading calendar cache: ${e.message}")
            null
        }
    }

    fun clearCalendarPayload(context: Context) {
        runCatching { File(context.filesDir, CACHE_FILE_NAME).delete() }
            .onFailure { Log.w(TAG, "Failed clearing calendar cache: ${it.message}") }
    }

    fun hasCoordinates(payload: JSONObject): Boolean {
        if (!payload.has("latitude") || !payload.has("longitude")) return false
        val lat = payload.optDouble("latitude", Double.NaN)
        val lng = payload.optDouble("longitude", Double.NaN)
        return !lat.isNaN() && !lng.isNaN() && lat in -90.0..90.0 && lng in -180.0..180.0
    }

    fun extractWindowDays(payload: JSONObject, windowDays: Int = 14): List<ScheduledDayEntry> {
        if (hasCoordinates(payload)) {
            val computed = calculateWindowWithAdhan2(payload, windowDays)
            if (computed.isNotEmpty()) return computed
        }
        return extractFromCachedCalendar(payload, windowDays)
    }

    private fun calculateWindowWithAdhan2(payload: JSONObject, windowDays: Int): List<ScheduledDayEntry> {
        return try {
            val coords = Coordinates(payload.getDouble("latitude"), payload.getDouble("longitude"))
            val params = resolveParameters(payload)
            val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
            val cal = Calendar.getInstance()
            val out = ArrayList<ScheduledDayEntry>(windowDays)
            for (offset in 0 until windowDays) {
                val day = (cal.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, offset) }
                val year = day.get(Calendar.YEAR)
                val month = day.get(Calendar.MONTH) + 1
                val dayOfMonth = day.get(Calendar.DAY_OF_MONTH)
                val pt = PrayerTimes(coords, DateComponents(year, month, dayOfMonth), params)
                val (hijriAr, hijriEn) = NativeHijriHelper.formatHijri(year, month, dayOfMonth)
                out.add(
                    ScheduledDayEntry(
                        dateKey = fmt.format(day.time),
                        hijriAr = hijriAr,
                        hijriEn = hijriEn,
                        prayerMillis = listOf(
                            pt.fajr.toEpochMilliseconds(),
                            pt.dhuhr.toEpochMilliseconds(),
                            pt.asr.toEpochMilliseconds(),
                            pt.maghrib.toEpochMilliseconds(),
                            pt.isha.toEpochMilliseconds(),
                        ),
                    )
                )
            }
            out
        } catch (e: Exception) {
            Log.w(TAG, "adhan2 calculation failed, using fallback cache: ${e.message}")
            emptyList()
        }
    }

    private fun resolveParameters(payload: JSONObject): CalculationParameters {
        val method = when (payload.optString("calculationMethod", "egyptian").lowercase(Locale.US)) {
            "muslim_world_league" -> CalculationMethod.MUSLIM_WORLD_LEAGUE
            "karachi" -> CalculationMethod.KARACHI
            "umm_al_qura" -> CalculationMethod.UMM_AL_QURA
            "dubai" -> CalculationMethod.DUBAI
            "moon_sighting_committee" -> CalculationMethod.MOON_SIGHTING_COMMITTEE
            "north_america" -> CalculationMethod.NORTH_AMERICA
            "kuwait" -> CalculationMethod.KUWAIT
            "qatar" -> CalculationMethod.QATAR
            "singapore" -> CalculationMethod.SINGAPORE
            "turkey" -> CalculationMethod.TURKEY
            else -> CalculationMethod.EGYPTIAN
        }
        val madhab = when (payload.optString("madhab", "shafi").lowercase(Locale.US)) {
            "hanafi" -> Madhab.HANAFI
            else -> Madhab.SHAFI
        }
        return method.parameters.copy(madhab = madhab)
    }

    private fun extractFromCachedCalendar(payload: JSONObject, windowDays: Int): List<ScheduledDayEntry> {
        val calendarDays = payload.optJSONArray("calendarDays") ?: return emptyList()
        val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
        val cal = Calendar.getInstance()
        val allowedKeys = LinkedHashSet<String>(windowDays)
        for (offset in 0 until windowDays) {
            val day = (cal.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, offset) }
            allowedKeys.add(fmt.format(day.time))
        }
        val out = ArrayList<ScheduledDayEntry>(windowDays)
        for (i in 0 until calendarDays.length()) {
            val item = calendarDays.optJSONObject(i) ?: continue
            val dateKey = item.optString("dateKey")
            if (!allowedKeys.contains(dateKey)) continue
            val prayersArr = item.optJSONArray("prayers") ?: continue
            if (prayersArr.length() < 5) continue
            out.add(
                ScheduledDayEntry(
                    dateKey = dateKey,
                    hijriAr = item.optString("hijriDateAr", ""),
                    hijriEn = item.optString("hijriDateEn", ""),
                    prayerMillis = (0 until 5).map { idx -> prayersArr.optLong(idx, 0L) },
                )
            )
        }
        return out
    }

    fun computeLastCachedMillis(payload: JSONObject): Long {
        if (hasCoordinates(payload)) return Long.MAX_VALUE
        val calendarDays = payload.optJSONArray("calendarDays")
        if (calendarDays != null && calendarDays.length() > 0) {
            val prayers = calendarDays.optJSONObject(calendarDays.length() - 1)?.optJSONArray("prayers")
            if (prayers != null && prayers.length() > 0) return prayers.optLong(prayers.length() - 1, 0L)
        }
        val entries = payload.optJSONArray("entries")
        if (entries != null && entries.length() > 0) {
            return entries.optJSONObject(entries.length() - 1)?.optLong("adhanAtMillis", 0L) ?: 0L
        }
        return 0L
    }

    fun computeCoverage(context: Context): Map<String, Any> {
        val now = System.currentTimeMillis()
        val cachedUntil = NativeScheduleStore.getCachedUntilMillis(context)
        val scheduledUntil = NativeScheduleStore.getScheduledUntilMillis(context)
        val scheduledDays = if (scheduledUntil > now) {
            ((scheduledUntil - now + DAY_MILLIS - 1) / DAY_MILLIS).toInt()
        } else {
            0
        }
        val payload = loadCalendarPayload(context) ?: NativeScheduleStore.loadPrayerPayload(context)
        val adhanEnabled = payload?.optBoolean("adhanEnabled", false) ?: false
        val preEnabled = payload?.optBoolean("preAlertEnabled", false) ?: false
        val azkarEnabled = NativeScheduleStore.loadAzkarPayload(context)?.optBoolean("enabled", false) ?: false
        val infiniteCalculation = (payload != null && hasCoordinates(payload)) || cachedUntil == Long.MAX_VALUE
        val cachedDays = when {
            infiniteCalculation -> scheduledDays
            cachedUntil > now -> ((cachedUntil - now + DAY_MILLIS - 1) / DAY_MILLIS).toInt()
            else -> 0
        }
        val anyEnabled = adhanEnabled || preEnabled || azkarEnabled
        return mapOf(
            "scheduledDaysAhead" to scheduledDays,
            "cachedDaysRemaining" to cachedDays,
            "autoRenewActive" to (anyEnabled && (infiniteCalculation || cachedDays > 0)),
            "infiniteCalculation" to (anyEnabled && infiniteCalculation),
        )
    }
}
