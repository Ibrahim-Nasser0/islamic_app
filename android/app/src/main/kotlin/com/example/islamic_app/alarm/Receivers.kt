package com.example.islamic_app.alarm

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.example.islamic_app.R

class PrayerAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_ADHAN = "com.example.islamic_app.action.ALARM_ADHAN"
        const val ACTION_PRE_PRAYER = "com.example.islamic_app.action.ALARM_PRE"
        private const val PRE_CHANNEL_ID = "zad_native_pre_prayer_v1"
        private const val ADHAN_FALLBACK_CHANNEL_PREFIX = "zad_adhan_fallback_"
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_ADHAN -> {
                val serviceIntent = Intent(context, AdhanForegroundService::class.java).apply {
                    action = AdhanForegroundService.ACTION_START
                    putExtras(intent)
                }
                runCatching {
                    ContextCompat.startForegroundService(context, serviceIntent)
                }.onFailure {
                    android.util.Log.w("PrayerAlarmReceiver", "Foreground service fallback: ${it.message}")
                    showFallbackAdhanNotification(context, intent)
                }
                runCatching { NativeAlarmReplenisher.replenishPrayers(context) }
                    .onFailure { android.util.Log.w("PrayerAlarmReceiver", "Replenish prayers failed: ${it.message}") }
            }
            ACTION_PRE_PRAYER -> {
                showPrePrayerNotification(context, intent)
                runCatching { NativeAlarmReplenisher.replenishPrayers(context) }
                    .onFailure { android.util.Log.w("PrayerAlarmReceiver", "Replenish prayers failed: ${it.message}") }
            }
        }
    }

    private fun showFallbackAdhanNotification(context: Context, intent: Intent) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val rawSound = intent.getStringExtra("rawSound") ?: "al_harram_regular"
        val channelId = "$ADHAN_FALLBACK_CHANNEL_PREFIX$rawSound"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            nm.getNotificationChannel(channelId) == null
        ) {
            val resId = context.resources.getIdentifier(rawSound, "raw", context.packageName)
            val soundUri = if (resId != 0) {
                Uri.parse("android.resource://${context.packageName}/raw/$rawSound")
            } else {
                android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_ALARM)
                    ?: android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_NOTIFICATION)
            }
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val ch = NotificationChannel(channelId, "تنبيه الأذان الاحتياطي", NotificationManager.IMPORTANCE_HIGH).apply {
                setSound(soundUri, attrs)
                enableVibration(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            nm.createNotificationChannel(ch)
        }
        val lang = intent.getStringExtra("languageCode") ?: "ar"
        val isAr = lang == "ar"
        val titleAr = intent.getStringExtra("titleAr") ?: "الصلاة"
        val titleEn = intent.getStringExtra("titleEn") ?: "Prayer"
        val notifId = intent.getIntExtra("alarmId", 2001)
        val lockIntent = Intent(context, SanctuaryLockActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(SanctuaryLockActivity.EXTRA_MODE, SanctuaryLockActivity.MODE_ADHAN)
            putExtras(intent)
        }
        val pending = PendingIntent.getActivity(
            context, notifId, lockIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notif = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(if (isAr) "حان الآن موعد صلاة $titleAr" else "It is now time for $titleEn Prayer")
            .setContentText(if (isAr) "الله أكبر • حي على الصلاة" else "Allahu Akbar • Come to Prayer")
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setContentIntent(pending)
            .setFullScreenIntent(pending, true)
            .build()
        runCatching { nm.notify(notifId, notif) }
    }

    private fun showPrePrayerNotification(context: Context, intent: Intent) {
        if (AdhanForegroundService.isPlaying) return
        val lang = intent.getStringExtra("languageCode") ?: "ar"
        val isAr = lang == "ar"
        val titleAr = intent.getStringExtra("titleAr") ?: "الصلاة"
        val titleEn = intent.getStringExtra("titleEn") ?: "Prayer"
        val notifId = intent.getIntExtra("alarmId", 1001)
        val offsetMin = intent.getIntExtra("preOffsetMinutes", 5).coerceAtLeast(1)
        val tone = intent.getStringExtra("preTone") ?: "chime"
        val rawSound = intent.getStringExtra("rawSound") ?: "pre_adhan_chime"
        val silent = tone == "silent" || rawSound.isBlank()
        val channelId = if (silent) "zad_pre_silent_v2" else "zad_pre_${rawSound}_v2"
        val channelName = if (isAr) "تنبيه ما قبل الصلاة ($titleAr)" else "Pre-Prayer Alert ($titleEn)"

        val nm = NotificationChannelRegistry.ensureSoundChannel(
            context, channelId, channelName, rawSound, silent = silent,
        )

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val pending = launchIntent?.let {
            PendingIntent.getActivity(
                context,
                notifId,
                it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        val notif = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(if (isAr) "اقتربت صلاة $titleAr" else "$titleEn Prayer in $offsetMin min")
            .setContentText(
                if (isAr) "بقي $offsetMin دقائق لدخول وقت الصلاة • استعد للوضوء والصلاة"
                else "$offsetMin minutes remaining • Prepare for Wudu & Prayer"
            )
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(pending)
            .build()
        nm.notify(notifId, notif)
    }
}

class NativeBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        NativeAlarmReplenisher.replenishAll(context)
    }
}
