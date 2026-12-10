package com.example.islamic_app.alarm

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.example.islamic_app.MainActivity
import com.example.islamic_app.R

class PostPrayerCheckinReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_POST_CHECKIN = "com.example.islamic_app.action.POST_PRAYER_CHECKIN"
        const val ACTION_POST_DONE = "com.example.islamic_app.action.POST_PRAYER_DONE"
        const val ACTION_POST_SNOOZE = "com.example.islamic_app.action.POST_PRAYER_SNOOZE"
        const val BASE_ALARM_ID = 4000
        const val BASE_SNOOZE_ID = 4900
    }

    override fun onReceive(context: Context, intent: Intent) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val prayerKey = intent.getStringExtra("prayerKey") ?: return
        val dateKey = intent.getStringExtra("dateKey") ?: return
        val pIdx = intent.getIntExtra("prayerIndex", 0).coerceIn(0, 4)
        val notifId = intent.getIntExtra("alarmId", BASE_ALARM_ID + pIdx)

        when (intent.action) {
            ACTION_POST_DONE -> {
                NativeScheduleStore.recordPrayerCheckin(context, dateKey, prayerKey)
                NativeScheduleStore.setPrayerSuppressed(context, dateKey, prayerKey, true)
                nm.cancel(notifId)
                nm.cancel(BASE_SNOOZE_ID + pIdx)
                val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                NativeAlarmDispatcher.cancelReceiver(
                    context, am, BASE_SNOOZE_ID + pIdx,
                    PostPrayerCheckinReceiver::class.java, ACTION_POST_CHECKIN,
                )
            }
            ACTION_POST_SNOOZE -> {
                nm.cancel(notifId)
                val alreadySnoozed = intent.getBooleanExtra("isSnoozed", false)
                if (alreadySnoozed) return
                val snoozeMin = intent.getIntExtra("snoozeMinutes", 15).coerceIn(5, 45)
                val nextPrayerAt = intent.getLongExtra("nextPrayerAtMillis", 0L)
                val targetMs = System.currentTimeMillis() + snoozeMin * 60_000L
                val safeLimit = if (nextPrayerAt > 0L) nextPrayerAt - 5 * 60_000L else Long.MAX_VALUE
                if (targetMs <= safeLimit) {
                    val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                    NativeAlarmDispatcher.schedulePostCheckin(
                        context = context,
                        am = am,
                        id = BASE_SNOOZE_ID + pIdx,
                        atMs = targetMs,
                        key = prayerKey,
                        prayerIndex = pIdx,
                        dateKey = dateKey,
                        titleAr = intent.getStringExtra("titleAr") ?: "الصلاة",
                        titleEn = intent.getStringExtra("titleEn") ?: "Prayer",
                        lang = intent.getStringExtra("languageCode") ?: "ar",
                        delayMin = snoozeMin,
                        snoozeMin = snoozeMin,
                        silent = intent.getBooleanExtra("silent", false),
                        nextPrayerAtMs = nextPrayerAt,
                        isSnoozed = true,
                    )
                }
            }
            ACTION_POST_CHECKIN -> {
                if (AdhanForegroundService.isPlaying) return
                if (NativeScheduleStore.isPrayerSuppressed(context, dateKey, prayerKey)) return
                showCheckinNotification(context, nm, intent, notifId, pIdx, dateKey, prayerKey)
                runCatching { NativeAlarmReplenisher.replenishPrayers(context) }
                    .onFailure { android.util.Log.w("PostPrayerCheckin", "Replenish failed: ${it.message}") }
            }
        }
    }

    private fun showCheckinNotification(
        context: Context,
        nm: NotificationManager,
        intent: Intent,
        notifId: Int,
        pIdx: Int,
        dateKey: String,
        prayerKey: String,
    ) {
        val lang = intent.getStringExtra("languageCode") ?: "ar"
        val isAr = lang == "ar"
        val titleAr = intent.getStringExtra("titleAr") ?: "الصلاة"
        val titleEn = intent.getStringExtra("titleEn") ?: "Prayer"
        val delayMin = intent.getIntExtra("delayMinutes", 30).coerceAtLeast(5)
        val snoozeMin = intent.getIntExtra("snoozeMinutes", 15).coerceIn(5, 45)
        val silent = intent.getBooleanExtra("silent", false)
        val isSnoozed = intent.getBooleanExtra("isSnoozed", false)
        val nextPrayerAt = intent.getLongExtra("nextPrayerAtMillis", 0L)

        val rawSound = if (silent) "" else "pre_adhan_chime"
        val channelId = if (silent) "zad_post_prayer_silent_v1" else "zad_post_prayer_chime_v1"
        val channelName = if (isAr) "متابعة الصلاة بعد الأذان" else "Post-Prayer Check-In"
        NotificationChannelRegistry.ensureSoundChannel(context, channelId, channelName, rawSound, silent = silent)

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("extra_route", "/worship-stats")
        }
        val contentPending = PendingIntent.getActivity(
            context, notifId, openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val doneIntent = Intent(context, PostPrayerCheckinReceiver::class.java).apply {
            action = ACTION_POST_DONE
            putExtra("alarmId", notifId)
            putExtra("prayerKey", prayerKey)
            putExtra("prayerIndex", pIdx)
            putExtra("dateKey", dateKey)
        }
        val donePending = PendingIntent.getBroadcast(
            context, notifId + 1000, doneIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val title = if (isAr) "هل صلّيت $titleAr؟" else "Did you pray $titleEn?"
        val body = if (isSnoozed) {
            if (isAr) "تذكير لطيف بأداء صلاة $titleAr قبل فوات وقتها"
            else "Gentle reminder to perform $titleEn Prayer before its window ends"
        } else {
            if (isAr) "مرّت $delayMin دقيقة على أذان $titleAr • سجّل صلاتك بلمسة واحدة"
            else "$delayMin min since $titleEn Adhan • Log your prayer in one tap"
        }

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(contentPending)
            .addAction(0, if (isAr) "صلّيت ✓" else "Prayed ✓", donePending)

        val canSnooze = !isSnoozed && (nextPrayerAt <= 0L || System.currentTimeMillis() + snoozeMin * 60_000L <= nextPrayerAt - 5 * 60_000L)
        if (canSnooze) {
            val snoozeIntent = Intent(context, PostPrayerCheckinReceiver::class.java).apply {
                action = ACTION_POST_SNOOZE
                putExtras(intent)
                putExtra("alarmId", notifId)
                putExtra("isSnoozed", false)
            }
            val snoozePending = PendingIntent.getBroadcast(
                context, notifId + 2000, snoozeIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val snoozeLabel = if (isAr) "لم أصلِّ بعد (ذكّرني)" else "Remind in ${snoozeMin}m"
            builder.addAction(0, snoozeLabel, snoozePending)
        }

        nm.notify(notifId, builder.build())
    }
}
