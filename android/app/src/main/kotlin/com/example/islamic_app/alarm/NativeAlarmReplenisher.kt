package com.example.islamic_app.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import java.util.Calendar

object NativeAlarmReplenisher {
    private const val TAG = "NativeAlarmReplenisher"
    private const val MAINTENANCE_ALARM_ID = 4999
    private const val JOB_ID_DAILY_REPLENISH = 4998
    private const val ACTION_DAILY_REPLENISH = "com.example.islamic_app.action.REPLENISH_ALARMS"
    private const val INTERVAL_24H_MILLIS = 24 * 60 * 60 * 1000L

    fun ensureMaintenanceScheduled(context: Context) {
        scheduleNextDailyAlarm(context)
        schedulePeriodicJob(context)
    }

    fun cancelMaintenance(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReplenishReceiver::class.java).apply {
            action = ACTION_DAILY_REPLENISH
        }
        val pi = PendingIntent.getBroadcast(
            context,
            MAINTENANCE_ALARM_ID,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pi != null) {
            alarmManager.cancel(pi)
            pi.cancel()
        }
        runCatching {
            val js = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
            js.cancel(JOB_ID_DAILY_REPLENISH)
        }.onFailure { Log.w(TAG, "Failed canceling replenish job: ${it.message}") }
    }

    fun replenishPrayers(context: Context) {
        val payload = NativeCalendarCache.loadCalendarPayload(context)
            ?: NativeScheduleStore.loadPrayerPayload(context)
            ?: return
        NativeAlarmScheduler.schedulePrayersFromPayload(context, payload)
    }

    fun replenishAzkar(context: Context) {
        val payload = NativeScheduleStore.loadAzkarPayload(context) ?: return
        NativeAlarmScheduler.scheduleAzkarFromPayload(context, payload)
    }

    fun replenishAll(context: Context) {
        replenishPrayers(context)
        replenishAzkar(context)
        SalawatSchedulerHelper.rescheduleIfActive(context)
        SeasonalSchedulerHelper.rescheduleIfActive(context)
        val prayerActive = hasEnabledPrayers(context)
        val azkarActive = NativeScheduleStore.loadAzkarPayload(context)?.optBoolean("enabled", false) ?: false
        val salawatActive = NativeScheduleStore.loadSalawatPayload(context)?.optBoolean("enabled", false) ?: false
        val seasonalActive = NativeScheduleStore.loadSeasonalPayload(context)?.optBoolean("enabled", false) ?: false
        if (prayerActive || azkarActive || salawatActive || seasonalActive) {
            ensureMaintenanceScheduled(context)
        } else {
            cancelMaintenance(context)
        }
    }

    private fun hasEnabledPrayers(context: Context): Boolean {
        val payload = NativeCalendarCache.loadCalendarPayload(context)
            ?: NativeScheduleStore.loadPrayerPayload(context)
            ?: return false
        return payload.optBoolean("adhanEnabled", false) ||
            payload.optBoolean("preAlertEnabled", false)
    }

    private fun scheduleNextDailyAlarm(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val nextCheck = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 3)
            set(Calendar.MINUTE, 15)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val intent = Intent(context, AlarmReplenishReceiver::class.java).apply {
            action = ACTION_DAILY_REPLENISH
        }
        val pi = PendingIntent.getBroadcast(
            context,
            MAINTENANCE_ALARM_ID,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        runCatching {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextCheck.timeInMillis, pi)
        }.onFailure { Log.w(TAG, "Failed scheduling maintenance alarm: ${it.message}") }
    }

    private fun schedulePeriodicJob(context: Context) {
        runCatching {
            val js = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                js.getPendingJob(JOB_ID_DAILY_REPLENISH) != null
            ) {
                return
            }
            val component = ComponentName(context, AlarmReplenishJobService::class.java)
            val builder = JobInfo.Builder(JOB_ID_DAILY_REPLENISH, component)
                .setPeriodic(INTERVAL_24H_MILLIS)
                .setPersisted(true)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                builder.setRequiresBatteryNotLow(false)
            }
            js.schedule(builder.build())
        }.onFailure { Log.w(TAG, "Failed scheduling periodic JobScheduler: ${it.message}") }
    }
}

class AlarmReplenishReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        NativeAlarmReplenisher.replenishAll(context)
    }
}

class AlarmReplenishJobService : JobService() {
    override fun onStartJob(params: JobParameters?): Boolean {
        NativeAlarmReplenisher.replenishAll(applicationContext)
        jobFinished(params, false)
        return false
    }

    override fun onStopJob(params: JobParameters?): Boolean = false
}
