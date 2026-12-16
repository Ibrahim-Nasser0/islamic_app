import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../../features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../features/hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../../features/notifications/data/datasources/windows_live_hud_snapshot.dart';
import '../../../features/quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../features/seasonal/presentation/cubit/eid_audio_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'windows_desktop_cubit.dart';
import 'windows_island_content_provider.dart';
import 'windows_island_focus_service.dart';
import 'windows_island_tasbeeh_helper.dart';
import 'windows_shell_service.dart';

/// Wires Phase 2 Pro Dynamic Island services, focus timer, Tasbeeh, & live Cubit streams.
class WindowsProIslandBinder {
  const WindowsProIslandBinder._();

  static final List<StreamSubscription<dynamic>> _subs = [];
  static VoidCallback? _eidListener;

  static void bind({
    required GetIt sl,
    required WindowsAlarmRuntime runtime,
    required WindowsIslandBridge island,
    required WindowsShellService shell,
  }) {
    final focus = sl.isRegistered<WindowsIslandFocusService>() ? sl<WindowsIslandFocusService>() : null;
    final tasbeeh = sl.isRegistered<WindowsIslandTasbeehHelper>() ? sl<WindowsIslandTasbeehHelper>() : null;
    final desktop = sl.isRegistered<WindowsDesktopCubit>() ? sl<WindowsDesktopCubit>() : null;

    if (focus != null && desktop != null) {
      focus.hydrateQuietUntil(desktop.state.islandQuietUntilEpochMs);
      focus.onTick = runtime.refreshCompactStatus;
      focus.onQuietPersisted = (ms) => desktop.setQuietUntilEpochMs(ms);
      focus.onFocusCompleted = (target) {
        final isAr = desktop.isRtl;
        final label = target.isNotEmpty
            ? (isAr ? 'اقتربت صلاة $target — حان وقت الوضوء' : '$target approaching — time for Wudu')
            : (isAr ? 'خذ نفساً واسترح بذكر الله' : 'Take a short break with Dhikr');
        unawaited(island.showAlert(
          alertType: 'salawat',
          title: isAr ? 'أحسنت! انتهت جلسة التركيز ⏱' : 'Focus session complete ⏱',
          subtitle: label,
          primaryActionId: 'salawat_plus_one',
          primaryLabel: isAr ? 'سبحان الله (+1 ﷺ)' : 'SubhanAllah (+1)',
          autoDismissMs: 14000,
        ));
      };
    }

    runtime.configureProCallbacks(
      compactExtrasProvider: ({required prayerEntries, required isAr}) =>
          WindowsIslandContentProvider.buildCompactExtras(sl, prayerEntries: prayerEntries, isAr: isAr),
      onDhikrSkipAction: () async {
        if (sl.isRegistered<TimedAzkarCubit>()) await sl<TimedAzkarCubit>().completeActiveDhikr();
      },
      onTasbeehStepAction: ({bool forceSalawat = false}) async => tasbeeh?.step(forceSalawat: forceSalawat),
      onTasbeehSwitchAction: () => tasbeeh?.switchFormula(),
      onFocusToggleAction: () {
        if (focus == null) return;
        final live = WindowsLiveHudSnapshot.compute(entries: runtime.prayerEntries, now: DateTime.now(), isAr: true);
        focus.toggleFocus(nextPrayerTime: live.nextPrayerTime, nextPrayerName: live.nextPrayerName);
      },
      onDndToggleAction: () async {
        await focus?.toggleQuietOneHour();
        await shell.rebuildTrayMenu();
      },
      onAudioToggleAction: () async {
        if (runtime.isAudioPlaying) {
          await runtime.stopAudio();
        } else {
          await EidAudioCubit.activeCubit?.togglePlayPause();
        }
      },
      onSaveIslandPositionAction: (xRatio) async => desktop?.setCustomXRatio(xRatio),
      onToggleExpandAction: (expanded) async =>
          desktop?.setIslandExpanded(expanded, pushConfig: false),
    );

    _cancelStreams();
    for (final cubit in [
      if (sl.isRegistered<DailyWirdCubit>()) sl<DailyWirdCubit>().stream,
      if (sl.isRegistered<DailyHadithCubit>()) sl<DailyHadithCubit>().stream,
      if (sl.isRegistered<WorshipCheckinCubit>()) sl<WorshipCheckinCubit>().stream,
      if (sl.isRegistered<DailySalawatCubit>()) sl<DailySalawatCubit>().stream,
    ]) {
      _subs.add(cubit.listen((_) => runtime.refreshCompactStatus()));
    }
    _eidListener = runtime.refreshCompactStatus;
    EidAudioCubit.globalIsPlaying.addListener(_eidListener!);
  }

  static void _cancelStreams() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    if (_eidListener != null) {
      EidAudioCubit.globalIsPlaying.removeListener(_eidListener!);
      _eidListener = null;
    }
  }
}
