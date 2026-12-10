package com.example.islamic_app.alarm

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

object NativeScheduleStore {
    private const val PREFS_NAME = "zad_native_alarms_prefs"
    private const val KEY_PRAYER_PAYLOAD = "prayer_payload_json"
    private const val KEY_AZKAR_PAYLOAD = "azkar_payload_json"
    private const val KEY_DHIKR_UPDATES = "pending_dhikr_updates_json"
    private const val KEY_PENDING_ROUTE = "pending_launch_route"
    private const val KEY_PENDING_ARGS = "pending_launch_args_json"
    private const val KEY_SCHEDULED_UNTIL = "scheduled_until_millis"
    private const val KEY_CACHED_UNTIL = "cached_until_millis"
    private const val KEY_SALAWAT_PAYLOAD = "salawat_payload_json"
    private const val KEY_SEASONAL_PAYLOAD = "seasonal_payload_json"
    private const val KEY_SALAWAT_COUNT = "pending_salawat_count"
    private const val KEY_PRAYER_CHECKINS = "pending_prayer_checkins_json"
    private const val KEY_SUPPRESSED_PRAYERS = "suppressed_post_prayers_set"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun savePrayerPayload(context: Context, json: String) {
        prefs(context).edit().putString(KEY_PRAYER_PAYLOAD, json).apply()
    }

    fun loadPrayerPayload(context: Context): JSONObject? {
        val raw = prefs(context).getString(KEY_PRAYER_PAYLOAD, null) ?: return null
        return runCatching { JSONObject(raw) }.getOrNull()
    }

    fun clearPrayerPayload(context: Context) {
        prefs(context).edit().remove(KEY_PRAYER_PAYLOAD).apply()
    }

    fun saveAzkarPayload(context: Context, json: String) {
        prefs(context).edit().putString(KEY_AZKAR_PAYLOAD, json).apply()
    }

    fun loadAzkarPayload(context: Context): JSONObject? {
        val raw = prefs(context).getString(KEY_AZKAR_PAYLOAD, null) ?: return null
        return runCatching { JSONObject(raw) }.getOrNull()
    }

    fun clearAzkarPayload(context: Context) {
        prefs(context).edit().remove(KEY_AZKAR_PAYLOAD).apply()
    }

    fun recordDhikrUpdate(
        context: Context,
        categoryId: String,
        dhikrId: String,
        remaining: Int,
    ) {
        val existingRaw = prefs(context).getString(KEY_DHIKR_UPDATES, "[]") ?: "[]"
        val array = runCatching { JSONArray(existingRaw) }.getOrElse { JSONArray() }
        val filtered = JSONArray()
        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            if (obj.optString("categoryId") == categoryId &&
                obj.optString("dhikrId") == dhikrId
            ) {
                continue
            }
            filtered.put(obj)
        }
        filtered.put(
            JSONObject().apply {
                put("categoryId", categoryId)
                put("dhikrId", dhikrId)
                put("remaining", remaining)
            }
        )
        prefs(context).edit().putString(KEY_DHIKR_UPDATES, filtered.toString()).apply()
    }

    fun consumeDhikrUpdates(context: Context): List<Map<String, Any>> {
        val raw = prefs(context).getString(KEY_DHIKR_UPDATES, null) ?: return emptyList()
        prefs(context).edit().remove(KEY_DHIKR_UPDATES).apply()
        val array = runCatching { JSONArray(raw) }.getOrNull() ?: return emptyList()
        val list = mutableListOf<Map<String, Any>>()
        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            list.add(
                mapOf(
                    "categoryId" to obj.optString("categoryId"),
                    "dhikrId" to obj.optString("dhikrId"),
                    "remaining" to obj.optInt("remaining"),
                )
            )
        }
        return list
    }

    fun savePendingLaunchRoute(context: Context, route: String, argsJson: String?) {
        prefs(context).edit()
            .putString(KEY_PENDING_ROUTE, route)
            .putString(KEY_PENDING_ARGS, argsJson)
            .apply()
    }

    fun consumePendingLaunchRoute(context: Context): Map<String, Any?>? {
        val p = prefs(context)
        val route = p.getString(KEY_PENDING_ROUTE, null) ?: return null
        val argsRaw = p.getString(KEY_PENDING_ARGS, null)
        p.edit().remove(KEY_PENDING_ROUTE).remove(KEY_PENDING_ARGS).apply()

        val argsMap = if (argsRaw != null) {
            runCatching {
                val obj = JSONObject(argsRaw)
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
        return mapOf("route" to route, "args" to argsMap)
    }

    fun saveCoverageTimestamps(context: Context, scheduledUntilMillis: Long, cachedUntilMillis: Long) {
        prefs(context).edit()
            .putLong(KEY_SCHEDULED_UNTIL, scheduledUntilMillis)
            .putLong(KEY_CACHED_UNTIL, cachedUntilMillis)
            .apply()
    }

    fun getScheduledUntilMillis(context: Context): Long =
        prefs(context).getLong(KEY_SCHEDULED_UNTIL, 0L)

    fun getCachedUntilMillis(context: Context): Long =
        prefs(context).getLong(KEY_CACHED_UNTIL, 0L)

    fun saveSalawatPayload(context: Context, json: String) =
        prefs(context).edit().putString(KEY_SALAWAT_PAYLOAD, json).apply()

    fun loadSalawatPayload(context: Context): JSONObject? {
        val raw = prefs(context).getString(KEY_SALAWAT_PAYLOAD, null) ?: return null
        return runCatching { JSONObject(raw) }.getOrNull()
    }

    fun saveSeasonalPayload(context: Context, json: String) =
        prefs(context).edit().putString(KEY_SEASONAL_PAYLOAD, json).apply()

    fun loadSeasonalPayload(context: Context): JSONObject? {
        val raw = prefs(context).getString(KEY_SEASONAL_PAYLOAD, null) ?: return null
        return runCatching { JSONObject(raw) }.getOrNull()
    }

    fun incrementSalawatCount(context: Context) {
        val p = prefs(context)
        p.edit().putInt(KEY_SALAWAT_COUNT, p.getInt(KEY_SALAWAT_COUNT, 0) + 1).apply()
    }

    fun consumeSalawatCount(context: Context): Int {
        val p = prefs(context)
        val count = p.getInt(KEY_SALAWAT_COUNT, 0)
        if (count > 0) p.edit().remove(KEY_SALAWAT_COUNT).apply()
        return count
    }

    fun recordPrayerCheckin(context: Context, dateKey: String, prayerKey: String) {
        val raw = prefs(context).getString(KEY_PRAYER_CHECKINS, "[]") ?: "[]"
        val arr = runCatching { JSONArray(raw) }.getOrElse { JSONArray() }
        for (i in 0 until arr.length()) {
            val o = arr.optJSONObject(i) ?: continue
            if (o.optString("dateKey") == dateKey && o.optString("prayerKey") == prayerKey) return
        }
        arr.put(JSONObject().apply {
            put("dateKey", dateKey)
            put("prayerKey", prayerKey)
        })
        prefs(context).edit().putString(KEY_PRAYER_CHECKINS, arr.toString()).apply()
    }

    fun consumePrayerCheckins(context: Context): List<Map<String, String>> {
        val raw = prefs(context).getString(KEY_PRAYER_CHECKINS, null) ?: return emptyList()
        prefs(context).edit().remove(KEY_PRAYER_CHECKINS).apply()
        val arr = runCatching { JSONArray(raw) }.getOrNull() ?: return emptyList()
        val list = mutableListOf<Map<String, String>>()
        for (i in 0 until arr.length()) {
            val o = arr.optJSONObject(i) ?: continue
            val d = o.optString("dateKey")
            val p = o.optString("prayerKey")
            if (d.isNotEmpty() && p.isNotEmpty()) list.add(mapOf("dateKey" to d, "prayerKey" to p))
        }
        return list
    }

    fun setPrayerSuppressed(context: Context, dateKey: String, prayerKey: String, suppressed: Boolean) {
        val token = "${dateKey}_$prayerKey"
        val current = (prefs(context).getStringSet(KEY_SUPPRESSED_PRAYERS, emptySet()) ?: emptySet())
            .filter { it.startsWith("${dateKey}_") }
            .toMutableSet()
        if (suppressed) current.add(token) else current.remove(token)
        prefs(context).edit().putStringSet(KEY_SUPPRESSED_PRAYERS, current).apply()
    }

    fun isPrayerSuppressed(context: Context, dateKey: String, prayerKey: String): Boolean {
        val set = prefs(context).getStringSet(KEY_SUPPRESSED_PRAYERS, emptySet()) ?: return false
        return set.contains("${dateKey}_$prayerKey")
    }
}
