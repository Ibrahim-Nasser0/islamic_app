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
  Future<void> Function()? onDhikrSkipAction;
  Future<void> Function()? onWirdMarkDoneAction;
  Future<void> Function()? onHadithNextAction;
  Future<void> Function(bool minimized)? onToggleMiniAction;
  Future<void> Function(bool expanded)? onToggleExpandAction;
  Future<void> Function({bool forceSalawat})? onTasbeehStepAction;
  VoidCallback? onTasbeehSwitchAction;
  VoidCallback? onFocusToggleAction;
  Future<void> Function()? onDndToggleAction;
  Future<void> Function()? onAudioToggleAction;
  Future<void> Function(double xRatio)? onSaveIslandPositionAction;
  AzkarSnapshotProvider? azkarSnapshotProvider;
  CompactExtrasProvider? compactExtrasProvider;
  VoidCallback? onOpenApp;

  void setBasic({
    void Function(String tooltip)? trayTooltip,
    Future<void> Function()? salawat,
    Future<void> Function(String dateKey, PrayerType type)? prayerCheckin,
    AzkarSnapshotProvider? azkarProvider,
    Future<void> Function()? dhikrStep,
    Future<void> Function()? wirdDone,
    Future<void> Function()? hadithNext,
    Future<void> Function(bool minimized)? toggleMini,
    VoidCallback? openApp,
  }) {
    onTrayTooltipChanged = trayTooltip;
    onSalawatAction = salawat;
    onPrayerCheckinAction = prayerCheckin;
    azkarSnapshotProvider = azkarProvider;
    onDhikrCountStepAction = dhikrStep;
    onWirdMarkDoneAction = wirdDone;
    onHadithNextAction = hadithNext;
    onToggleMiniAction = toggleMini;
    onOpenApp = openApp;
  }

  void setPro({
    CompactExtrasProvider? extras, Future<void> Function()? dhikrSkip,
    Future<void> Function({bool forceSalawat})? tasbeehStep, VoidCallback? tasbeehSwitch,
    VoidCallback? focusToggle, Future<void> Function()? dndToggle,
    Future<void> Function()? audioToggle, Future<void> Function(double xRatio)? saveX,
    Future<void> Function(bool expanded)? toggleExpand,
  }) {
    compactExtrasProvider = extras ?? compactExtrasProvider;
    onDhikrSkipAction = dhikrSkip ?? onDhikrSkipAction;
    onTasbeehStepAction = tasbeehStep ?? onTasbeehStepAction;
    onTasbeehSwitchAction = tasbeehSwitch ?? onTasbeehSwitchAction;
    onFocusToggleAction = focusToggle ?? onFocusToggleAction;
    onDndToggleAction = dndToggle ?? onDndToggleAction;
    onAudioToggleAction = audioToggle ?? onAudioToggleAction;
    onSaveIslandPositionAction = saveX ?? onSaveIslandPositionAction;
    onToggleExpandAction = toggleExpand ?? onToggleExpandAction;
  }

  /// Routes an interactive Island button, drag event, hotkey, or notification action.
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
      case 'hotkey_toggle_mini':
        await onToggleMiniAction?.call(payload['minimized'] == 'true');
        return;
      case 'toggle_expand_island':
        await onToggleExpandAction?.call(payload['expanded'] == 'true');
        return;
      case 'hadith_stream_next':
        await onHadithNextAction?.call();
        refreshCompact();
        return;
      case 'save_island_x':
        final x = double.tryParse(payload['xRatio']?.toString() ?? '-1') ?? -1.0;
        if (x >= 0) await onSaveIslandPositionAction?.call(x.clamp(0.0, 1.0));
        return;
      case 'dhikr_count_step':
        await onDhikrCountStepAction?.call();
        refreshCompact();
        return;
      case 'azkar_skip':
        await onDhikrSkipAction?.call();
        refreshCompact();
        return;
      case 'tasbeeh_step':
        await onTasbeehStepAction?.call(forceSalawat: false);
        refreshCompact();
        return;
      case 'hotkey_quick_tasbeeh':
        await onTasbeehStepAction?.call(forceSalawat: true);
        refreshCompact();
        return;
      case 'tasbeeh_switch_formula':
        onTasbeehSwitchAction?.call();
        refreshCompact();
        return;
      case 'focus_toggle':
        onFocusToggleAction?.call();
        refreshCompact();
        return;
      case 'dnd_toggle':
        await onDndToggleAction?.call();
        refreshCompact();
        return;
      case 'audio_toggle':
        await onAudioToggleAction?.call();
        refreshCompact();
        return;
      case 'audio_stop':
        await stopAudio();
        refreshCompact();
        return;
      case 'wird_mark_done':
        await onWirdMarkDoneAction?.call();
        refreshCompact();
        break;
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
      case 'prayer_grace_done':
      case 'post_prayer_done':
        final type = PrayerType.values.where((p) => p.name == prayerKey).firstOrNull;
        if (type != null) {
          setSuppressed(dateKey, prayerKey, true);
          await onPrayerCheckinAction?.call(dateKey, type);
        }
        refreshCompact();
        if (actionId == 'prayer_grace_done') return;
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
