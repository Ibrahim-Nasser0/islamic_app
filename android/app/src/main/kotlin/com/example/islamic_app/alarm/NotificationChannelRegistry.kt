package com.example.islamic_app.alarm

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build

/**
 * Central Android NotificationChannel builder using versioned per-tone channel IDs
 * so changing audio cues cleanly replaces Android 8+ cached channel sounds.
 */
object NotificationChannelRegistry {
    fun resolveRawUri(context: Context, rawSound: String): Uri? {
        if (rawSound.isBlank()) return null
        val resId = context.resources.getIdentifier(rawSound, "raw", context.packageName)
        return if (resId != 0) {
            Uri.parse("android.resource://${context.packageName}/raw/$rawSound")
        } else {
            null
        }
    }

    fun ensureSoundChannel(
        context: Context,
        channelId: String,
        channelName: String,
        rawSound: String,
        silent: Boolean = false,
        importance: Int = NotificationManager.IMPORTANCE_HIGH,
    ): NotificationManager {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            nm.getNotificationChannel(channelId) == null
        ) {
            val ch = NotificationChannel(channelId, channelName, importance).apply {
                enableVibration(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                if (silent || rawSound.isBlank()) {
                    setSound(null, null)
                } else {
                    val uri = resolveRawUri(context, rawSound)
                        ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    val attrs = AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                    setSound(uri, attrs)
                }
            }
            nm.createNotificationChannel(ch)
        }
        return nm
    }

    fun resolvePreRawSound(toneKey: String, prayerKey: String): String = when (toneKey) {
        "prayer_voice" -> when (prayerKey.lowercase()) {
            "fajr", "dhuhr", "asr", "maghrib", "isha" -> "pre_adhan_${prayerKey.lowercase()}"
            else -> "pre_adhan_chime"
        }
        "zedge_call" -> "pre_adhan_zedge"
        "chime" -> "pre_adhan_chime"
        "silent" -> ""
        else -> "pre_adhan_chime"
    }
}
