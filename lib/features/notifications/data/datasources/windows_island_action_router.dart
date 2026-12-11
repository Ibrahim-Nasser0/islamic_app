import 'package:flutter/foundation.dart';

import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../domain/services/post_prayer_schedule_calculator.dart';
import 'windows_alarm_dispatcher.dart';
import 'windows_island_bridge.dart';
import 'windows_island_spiritual_helper.dart';

/// Holds Dynamic Island / Windows action callbacks and dispatches incoming button events.
class WindowsIslandActionRouter {
  void Function(String tooltip)? onTrayTooltipChanged;
  Future<void> Function()? onSalawatAction;
  Future<void> Function(String dateKey, PrayerType type)? onPrayerCheckinAction;
  Future<void> Function()? onDhikrCountStepAction;
  Future<void> Function()? onWirdMarkDoneAction;
  Future<void> Function()? onHadithNextAction;
  Future<void> Function(bool minimized)? onToggleMiniAction;
  AzkarSnapshotProvider? azkarSnapshotProvider;
  VoidCallback? onOpenApp;

  /// Routes an interactive Island button or notification action by [actionId].
  Future<void> handle({
    required String actionId,
    required Map<String, dynamic> payload,
    required DateTime now,
    required bool isAr,
    required WindowsIslandBridge island,
    required WindowsAlarmDispatcher dispatcher,
    required WindowsSpiritualSpotlightScheduler spotlight,
    required Set<String> suppressedCheckins,
    required void Function(String dateKey, String prayerKey, bool suppressed) setSuppressed,
    required void Function(Duration delay, Future<void> Function() task) scheduleTimer,
    required VoidCallback refreshCompact,
    required Future<void> Function() stopAudio,
  }) async {
    final dateKey = payload['dateKey']?.toString() ?? PostPrayerScheduleCalculator.formatDateKey(now);
    final prayerKey = payload['prayerKey']?.toString() ?? '';
    switch (actionId) {
      case 'toggle_mini_island':
        await onToggleMiniAction?.call(payload['minimized'] == 'true');
        return;
      case 'dhikr_count_step':
        await onDhikrCountStepAction?.call();
        refreshCompact();
        return;
      case 'wird_mark_done':
        await onWirdMarkDoneAction?.call();
      case 'hadith_next':
        await onHadithNextAction?.call();
        await spotlight.triggerNow(isAr: isAr, forceHadith: true);
        return;
      case 'dismiss_spotlight':
        break;
      case 'stop_adhan':
        await stopAudio();
      case 'open_app':
        onOpenApp?.call();
        return;
      case 'salawat_plus_one':
        await onSalawatAction?.call();
      case 'post_prayer_done':
        final type = PrayerType.values.where((p) => p.name == prayerKey).firstOrNull;
        if (type != null) {
          setSuppressed(dateKey, prayerKey, true);
          await onPrayerCheckinAction?.call(dateKey, type);
        }
      case 'post_prayer_snooze':
        final snooze = int.tryParse(payload['snoozeMin']?.toString() ?? '15') ?? 15;
        final name = payload['prayerName']?.toString() ?? prayerKey;
        scheduleTimer(Duration(minutes: snooze), () => dispatcher.firePostPrayerCheckin(
          dateKey: dateKey, prayerKey: prayerKey, prayerName: name,
          isAr: isAr, silent: false, snoozeMin: snooze, suppressedKeys: suppressedCheckins,
        ));
    }
    await island.dismissAlert();
  }
}
