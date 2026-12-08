package com.example.islamic_app.alarm

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import com.example.islamic_app.R

class AzkarAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_AZKAR_REMINDER = "com.example.islamic_app.action.ALARM_AZKAR"
        const val ACTION_SNOOZE_AZKAR = "com.example.islamic_app.action.SNOOZE_AZKAR"
        private const val AZKAR_CHANNEL_ID = "zad_native_azkar_v1"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val categoryId = intent.getStringExtra("categoryId") ?: "morning"
        val lang = intent.getStringExtra("languageCode") ?: "ar"
        val notifId = intent.getIntExtra("alarmId", 3001)
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (intent.action == ACTION_SNOOZE_AZKAR) {
            nm.cancel(notifId)
            NativeAlarmScheduler.scheduleAzkarSnooze(context, categoryId, lang)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            nm.getNotificationChannel(AZKAR_CHANNEL_ID) == null
        ) {
            nm.createNotificationChannel(
                NotificationChannel(
                    AZKAR_CHANNEL_ID,
                    "أذكار الصباح والمساء",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    enableVibration(true)
                    lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                }
            )
        }

        val openLockAzkar = Intent(context, SanctuaryLockActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(SanctuaryLockActivity.EXTRA_MODE, SanctuaryLockActivity.MODE_AZKAR)
            putExtra("categoryId", categoryId)
            putExtra("languageCode", lang)
        }
        val contentPending = PendingIntent.getActivity(
            context,
            notifId + 100,
            openLockAzkar,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val snoozeIntent = Intent(context, AzkarAlarmReceiver::class.java).apply {
            action = ACTION_SNOOZE_AZKAR
            putExtra("alarmId", notifId)
            putExtra("categoryId", categoryId)
            putExtra("languageCode", lang)
        }
        val snoozePending = PendingIntent.getBroadcast(
            context,
            notifId + 200,
            snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val isAr = lang == "ar"
        val isMorning = categoryId == "morning"
        val title = when {
            isAr && isMorning -> "أذكار الصباح ☀️"
            isAr -> "أذكار المساء 🌙"
            isMorning -> "Morning Azkar ☀️"
            else -> "Evening Azkar 🌙"
        }
        val body = when {
            isAr && isMorning -> "أصبحنا وأصبح الملك لله • اقرأ أذكارك مباشرة"
            isAr -> "أمسينا وأمسى الملك لله • حصّن نفسك بالذكر"
            else -> "Fortress of the Muslim • Tap to read interactively"
        }

        val notif = NotificationCompat.Builder(context, AZKAR_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_mosque)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(contentPending)
            .addAction(0, if (isAr) "بدء الأذكار" else "Start Azkar", contentPending)
            .addAction(0, if (isAr) "تأجيل 30 د" else "Snooze 30m", snoozePending)
            .build()
        nm.notify(notifId, notif)
        runCatching { NativeAlarmReplenisher.replenishAzkar(context) }
            .onFailure { android.util.Log.w("AzkarAlarmReceiver", "Replenish azkar failed: ${it.message}") }
    }
}
