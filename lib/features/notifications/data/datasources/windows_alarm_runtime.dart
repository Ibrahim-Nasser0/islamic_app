import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/database/daos/worship_stats_dao.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../settings/data/datasources/windows_desktop_store.dart';
import '../../domain/services/salawat_schedule_calculator.dart';
import 'windows_alarm_dispatcher.dart';
import 'windows_audio_player.dart';
import 'windows_compact_hud_snapshot.dart';
import 'windows_island_action_router.dart';
import 'windows_island_bridge.dart';
import 'windows_island_compact_payload.dart';
import 'windows_island_spiritual_helper.dart';

/// In-process Windows timer runtime managing Prayer, Pre-Adhan, Check-In, Salawat, & Island HUD.
class WindowsAlarmRuntime {
  final WindowsIslandBridge _island;
  final WindowsAlarmAudioPlayer _audio;
  final WindowsDesktopStore? _desktopStore;
  late final WindowsAlarmDispatcher _dispatcher;
  late final WindowsSpiritualSpotlightScheduler _spotlight;
  final WindowsIslandActionRouter _actions = WindowsIslandActionRouter();
  final DateTime Function() _clock;

  final List<Timer> _prayerTimers = [];
  Timer? _salawatTimer;
  Timer? _ticker;
  String _lastCompactSig = '';
  final Set<String> _suppressedCheckins = {};
  List<Map<String, dynamic>> _prayerEntries = const [];
  Map<String, dynamic> _lastPrayerPayload = const {};
  Map<String, dynamic> _lastSalawatPayload = const {};

  WindowsAlarmRuntime({
    required WindowsIslandBridge island, WindowsAlarmAudioPlayer? audio,
    WindowsDesktopStore? desktopStore, WorshipStatsDao? worshipStatsDao, DateTime Function()? clock,
  })  : _island = island, _audio = audio ?? AudioPlayersWindowsAlarmPlayer(), _desktopStore = desktopStore, _clock = clock ?? DateTime.now {
    _dispatcher = WindowsAlarmDispatcher(island: _island, audio: _audio, desktopStore: desktopStore, worshipStatsDao: worshipStatsDao);
    _spotlight = WindowsSpiritualSpotlightScheduler(_island);
  }

  bool get isAudioPlaying => _audio.isPlaying;
  int get activePrayerTimerCount => _prayerTimers.length;
  bool get _isAr => (_lastPrayerPayload['languageCode']?.toString() ?? 'ar') == 'ar';

  void configureCallbacks({
    WindowsToastInvoker? toastInvoker, VoidCallback? onAdhanStarted,
    void Function(String tooltip)? onTrayTooltipChanged, Future<void> Function()? onSalawatAction,
    Future<void> Function(String dateKey, PrayerType type)? onPrayerCheckinAction,
    AzkarSnapshotProvider? azkarSnapshotProvider, SpiritualCardProvider? spiritualCardProvider,
    Future<void> Function()? onDhikrCountStepAction, Future<void> Function()? onWirdMarkDoneAction,
    Future<void> Function()? onHadithNextAction, Future<void> Function(bool minimized)? onToggleMiniAction,
    VoidCallback? onOpenApp,
  }) {
    _dispatcher.toastInvoker = toastInvoker;
    _dispatcher.onAdhanStarted = onAdhanStarted;
    _spotlight.cardProvider = spiritualCardProvider;
    _actions.setBasic(
      trayTooltip: onTrayTooltipChanged, salawat: onSalawatAction, prayerCheckin: onPrayerCheckinAction,
      azkarProvider: azkarSnapshotProvider, dhikrStep: onDhikrCountStepAction, wirdDone: onWirdMarkDoneAction,
      hadithNext: onHadithNextAction, toggleMini: onToggleMiniAction, openApp: onOpenApp,
    );
  }

  /// Registers Phase 2/3 Pro callbacks without bloating [configureCallbacks].
  void configureProCallbacks({
    CompactExtrasProvider? compactExtrasProvider, Future<void> Function()? onDhikrSkipAction,
    Future<void> Function({bool forceSalawat})? onTasbeehStepAction, VoidCallback? onTasbeehSwitchAction,
    VoidCallback? onFocusToggleAction, Future<void> Function()? onDndToggleAction,
    Future<void> Function()? onAudioToggleAction, Future<void> Function(double xRatio)? onSaveIslandPositionAction,
    Future<void> Function(bool expanded)? onToggleExpandAction,
  }) => _actions.setPro(
        extras: compactExtrasProvider, dhikrSkip: onDhikrSkipAction, tasbeehStep: onTasbeehStepAction,
        tasbeehSwitch: onTasbeehSwitchAction, focusToggle: onFocusToggleAction,
        dndToggle: onDndToggleAction, audioToggle: onAudioToggleAction, saveX: onSaveIslandPositionAction,
        toggleExpand: onToggleExpandAction,
      );

  List<Map<String, dynamic>> get prayerEntries => _prayerEntries;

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
      _dispatcher.schedulePrayerEntry(entry: entry, payload: payload, now: now, suppressedKeys: _suppressedCheckins, enqueue: _scheduleTimer);
    }
    _resetTrayTicker();
    refreshCompactStatus();
    resyncSpiritualSpotlight();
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

  void resyncSpiritualSpotlight() {
    final prefs = _desktopStore?.load();
    final isQuiet = (prefs?.islandQuietUntilEpochMs ?? 0) > _clock().millisecondsSinceEpoch;
    _spotlight.configureSchedule(
      enabled: (prefs?.islandShowSpiritualSpotlight ?? true) && !isQuiet,
      intervalMinutes: prefs?.islandSpotlightIntervalMinutes ?? 30,
      isArProvider: () => _isAr,
    );
  }

  Future<bool> triggerSpiritualSpotlightNow({bool? forceHadith}) =>
      _spotlight.triggerNow(isAr: _isAr, forceHadith: forceHadith);

  Future<void> previewAdhan(Map<String, dynamic> payload) {
    final isAr = (payload['languageCode']?.toString() ?? 'ar') == 'ar';
    final name = isAr ? (payload['titleAr'] ?? payload['nameAr'] ?? 'الفجر') : (payload['titleEn'] ?? payload['nameEn'] ?? 'Fajr');
    final sound = (payload['rawSound'] ?? payload['regularRawSound'] ?? 'harram_regular').toString();
    return _dispatcher.fireAdhan(
      prayerKey: payload['prayerKey']?.toString() ?? 'dhuhr', prayerName: '$name', isAr: isAr, rawSound: sound,
    );
  }

  Future<void> handleIslandAction(String actionId, Map<String, dynamic> payload) => _actions.handle(
        actionId: actionId, payload: payload, now: _clock(), isAr: _isAr, island: _island, dispatcher: _dispatcher, spotlight: _spotlight,
        suppressedCheckins: _suppressedCheckins, setSuppressed: setPostPrayerSuppressed,
        scheduleTimer: _scheduleTimer, refreshCompact: refreshCompactStatus, stopAudio: stopAudio,
      );

  Future<void> resyncAfterSystemWake() async {
    if (_lastPrayerPayload.isNotEmpty) await syncPrayerPayload(_lastPrayerPayload);
    if (_lastSalawatPayload.isNotEmpty) await syncSalawatPayload(_lastSalawatPayload);
  }

  void refreshCompactStatus() {
    final snap = WindowsCompactHudSnapshot.compute(entries: _prayerEntries, now: _clock(), isAr: _isAr);
    final azkar = (_desktopStore?.load().islandShowAzkar ?? true) ? _actions.azkarSnapshotProvider?.call(isAr: _isAr) : null;
    final rawExtras = _actions.compactExtrasProvider?.call(prayerEntries: _prayerEntries, isAr: _isAr) ?? const WindowsIslandCompactExtras();
    final extras = rawExtras.withPrayerEpochs(
      prevEpochMs: snap?.prevPrayerEpochMs ?? 0,
      nextEpochMs: snap?.nextPrayerEpochMs ?? 0,
    );
    if (snap == null && azkar == null && !extras.focusActive && !extras.audioPlaying) return;
    if (snap != null) _actions.onTrayTooltipChanged?.call(snap.tooltip);
    final pName = snap?.prayerName ?? (_isAr ? 'نُورَك' : 'Noorak'), cd = snap?.countdownText ?? '--:--:--';
    final sig = '$pName|${snap?.timeText}|${extras.nextPrayerEpochMs}|${azkar?.header}|${azkar?.actionLabel}|${extras.preAdhanActive}|${extras.prayerGraceActive}|${extras.focusLabel}|${extras.tasbeehFormula}|${extras.tasbeehCountText}|${extras.wirdDone}|${extras.wirdTitle}|${extras.hadithText}|${extras.preferHadithInStream}|${extras.audioPlaying}|${extras.dndLabel}|${extras.seasonalBanner}';
    if (sig == _lastCompactSig) return;
    _lastCompactSig = sig;
    unawaited(_island.updateCompact(
      prayerName: pName, countdownText: cd, timeText: snap?.timeText ?? '', progress: snap?.progress ?? 0.0,
      openAppLabel: snap?.openAppLabel ?? (_isAr ? 'فتح نُورَك' : 'Open Noorak'), salawatLabel: snap?.salawatLabel ?? '+1 ﷺ',
      azkarActive: azkar != null, azkarHeader: azkar?.header ?? '', azkarText: azkar?.text ?? '', compactAzkarSnippet: azkar?.compactSnippet ?? '',
      azkarActionLabel: azkar?.actionLabel ?? '', azkarProgress: azkar?.progress ?? 0.0, extras: extras,
    ));
  }

  void _resetTrayTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 60), (_) => refreshCompactStatus());
  }

  Future<void> stopAudio() => _audio.stop();
  Future<void> setVolume(double volume) => _audio.setVolume(volume);
  void cancelAllPrayerAlarms() => _cancelPrayerTimers();
  Future<void> dispose() async {
    _cancelPrayerTimers(); _salawatTimer?.cancel(); _ticker?.cancel(); _spotlight.dispose(); await _audio.dispose();
  }

  void _scheduleTimer(Duration delay, Future<void> Function() task) => _prayerTimers.add(Timer(
        delay, () => unawaited(task().catchError((Object e) => debugPrint('[WindowsAlarmRuntime] timer error: $e'))),
      ));

  void _cancelPrayerTimers() {
    for (final t in _prayerTimers) {
      t.cancel();
    }
    _prayerTimers.clear();
  }
}
