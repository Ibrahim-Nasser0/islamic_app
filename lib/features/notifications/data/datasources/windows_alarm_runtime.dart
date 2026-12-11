import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/database/daos/worship_stats_dao.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../settings/data/datasources/windows_desktop_store.dart';
import '../../domain/services/post_prayer_schedule_calculator.dart';
import '../../domain/services/salawat_schedule_calculator.dart';
import 'windows_alarm_dispatcher.dart';
import 'windows_audio_player.dart';
import 'windows_compact_hud_snapshot.dart';
import 'windows_island_bridge.dart';

/// In-process Windows timer runtime managing Prayer, Pre-Adhan, Check-In, Salawat, & Island HUD.
class WindowsAlarmRuntime {
  final WindowsIslandBridge _island;
  final WindowsAlarmAudioPlayer _audio;
  late final WindowsAlarmDispatcher _dispatcher;
  final DateTime Function() _clock;

  final List<Timer> _prayerTimers = [];
  Timer? _salawatTimer;
  Timer? _ticker;
  final Set<String> _suppressedCheckins = {};
  List<Map<String, dynamic>> _prayerEntries = const [];
  Map<String, dynamic> _lastPrayerPayload = const {};
  Map<String, dynamic> _lastSalawatPayload = const {};

  void Function(String tooltip)? _onTrayTooltipChanged;
  Future<void> Function()? _onSalawatAction;
  Future<void> Function(String dateKey, PrayerType type)? _onPrayerCheckinAction;
  VoidCallback? _onOpenApp;

  WindowsAlarmRuntime({
    required WindowsIslandBridge island,
    WindowsAlarmAudioPlayer? audio,
    WindowsDesktopStore? desktopStore,
    WorshipStatsDao? worshipStatsDao,
    DateTime Function()? clock,
  })  : _island = island,
        _audio = audio ?? AudioPlayersWindowsAlarmPlayer(),
        _clock = clock ?? DateTime.now {
    _dispatcher = WindowsAlarmDispatcher(
      island: _island,
      audio: _audio,
      desktopStore: desktopStore,
      worshipStatsDao: worshipStatsDao,
    );
  }

  bool get isAudioPlaying => _audio.isPlaying;
  int get activePrayerTimerCount => _prayerTimers.length;

  void configureCallbacks({
    WindowsToastInvoker? toastInvoker,
    VoidCallback? onAdhanStarted,
    void Function(String tooltip)? onTrayTooltipChanged,
    Future<void> Function()? onSalawatAction,
    Future<void> Function(String dateKey, PrayerType type)? onPrayerCheckinAction,
    VoidCallback? onOpenApp,
  }) {
    _dispatcher.toastInvoker = toastInvoker;
    _dispatcher.onAdhanStarted = onAdhanStarted;
    _onTrayTooltipChanged = onTrayTooltipChanged;
    _onSalawatAction = onSalawatAction;
    _onPrayerCheckinAction = onPrayerCheckinAction;
    _onOpenApp = onOpenApp;
  }

  void setPostPrayerSuppressed(String dateKey, String prayerKey, bool suppressed) {
    final k = '$dateKey:$prayerKey';
    suppressed ? _suppressedCheckins.add(k) : _suppressedCheckins.remove(k);
  }

  Future<void> syncPrayerPayload(Map<String, dynamic> payload) async {
    _lastPrayerPayload = payload;
    _cancelPrayerTimers();
    final rawEntries = payload['entries'];
    if (rawEntries is! List) return;
    _prayerEntries =
        rawEntries.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

    final now = _clock();
    for (final entry in _prayerEntries) {
      _dispatcher.schedulePrayerEntry(
        entry: entry,
        payload: payload,
        now: now,
        suppressedKeys: _suppressedCheckins,
        enqueue: _scheduleTimer,
      );
    }
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) => refreshCompactStatus());
    refreshCompactStatus();
  }

  Future<void> syncSalawatPayload(Map<String, dynamic> payload) async {
    _lastSalawatPayload = payload;
    _salawatTimer?.cancel();
    if (payload['enabled'] != true) return;
    final next = SalawatScheduleCalculator.computeNextSalawatTrigger(
      from: _clock(),
      intervalMinutes: (payload['intervalMinutes'] as num?)?.toInt() ?? 60,
      quietEnabled: payload['quietEnabled'] != false,
      quietStartMinutes: (payload['quietStartMinutes'] as num?)?.toInt() ?? 23 * 60,
      quietEndMinutes: (payload['quietEndMinutes'] as num?)?.toInt() ?? 5 * 60,
    );
    final delay = next.difference(_clock());
    _salawatTimer = Timer(delay.isNegative ? const Duration(seconds: 5) : delay, () async {
      await _dispatcher.fireSalawat(payload);
      await syncSalawatPayload(_lastSalawatPayload);
    });
  }

  Future<void> previewAdhan(Map<String, dynamic> payload) {
    final isAr = (payload['languageCode']?.toString() ?? 'ar') == 'ar';
    return _dispatcher.fireAdhan(
      prayerKey: payload['prayerKey']?.toString() ?? 'dhuhr',
      prayerName: isAr ? (payload['nameAr']?.toString() ?? 'الظهر') : (payload['nameEn']?.toString() ?? 'Dhuhr'),
      isAr: isAr,
      rawSound: payload['regularRawSound']?.toString() ?? 'harram_regular',
    );
  }

  Future<void> handleIslandAction(String actionId, Map<String, dynamic> payload) async {
    final dateKey = payload['dateKey']?.toString() ?? PostPrayerScheduleCalculator.formatDateKey(_clock());
    final prayerKey = payload['prayerKey']?.toString() ?? '';
    switch (actionId) {
      case 'stop_adhan':
        await stopAudio();
      case 'open_app':
        _onOpenApp?.call();
        return;
      case 'salawat_plus_one':
        await _onSalawatAction?.call();
      case 'post_prayer_done':
        final type = PrayerType.values.where((p) => p.name == prayerKey).firstOrNull;
        if (type != null) {
          setPostPrayerSuppressed(dateKey, prayerKey, true);
          await _onPrayerCheckinAction?.call(dateKey, type);
        }
      case 'post_prayer_snooze':
        final snooze = int.tryParse(payload['snoozeMin']?.toString() ?? '15') ?? 15;
        final name = payload['prayerName']?.toString() ?? prayerKey;
        final isAr = (_lastPrayerPayload['languageCode']?.toString() ?? 'ar') == 'ar';
        _scheduleTimer(Duration(minutes: snooze), () => _dispatcher.firePostPrayerCheckin(
          dateKey: dateKey, prayerKey: prayerKey, prayerName: name,
          isAr: isAr, silent: false, snoozeMin: snooze, suppressedKeys: _suppressedCheckins,
        ));
    }
    await _island.dismissAlert();
  }

  Future<void> resyncAfterSystemWake() async {
    if (_lastPrayerPayload.isNotEmpty) await syncPrayerPayload(_lastPrayerPayload);
    if (_lastSalawatPayload.isNotEmpty) await syncSalawatPayload(_lastSalawatPayload);
  }

  void refreshCompactStatus() {
    final snap = WindowsCompactHudSnapshot.compute(
      entries: _prayerEntries,
      now: _clock(),
      isAr: (_lastPrayerPayload['languageCode']?.toString() ?? 'ar') == 'ar',
    );
    if (snap == null) return;
    _onTrayTooltipChanged?.call(snap.tooltip);
    unawaited(_island.updateCompact(
      prayerName: snap.prayerName, countdownText: snap.countdownText,
      timeText: snap.timeText, progress: snap.progress,
      openAppLabel: snap.openAppLabel, salawatLabel: snap.salawatLabel,
    ));
  }

  Future<void> stopAudio() => _audio.stop();
  Future<void> setVolume(double volume) => _audio.setVolume(volume);
  void cancelAllPrayerAlarms() => _cancelPrayerTimers();

  Future<void> dispose() async {
    _cancelPrayerTimers();
    _salawatTimer?.cancel();
    _ticker?.cancel();
    await _audio.dispose();
  }

  void _scheduleTimer(Duration delay, Future<void> Function() task) {
    _prayerTimers.add(Timer(delay, () {
      unawaited(task().catchError((Object e) => debugPrint('[WindowsAlarmRuntime] timer error: $e')));
    }));
  }

  void _cancelPrayerTimers() {
    for (final t in _prayerTimers) {
      t.cancel();
    }
    _prayerTimers.clear();
  }
}
