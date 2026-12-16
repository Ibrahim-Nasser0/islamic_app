import 'dart:async';

import 'package:flutter/foundation.dart';

/// Immutable snapshot of desktop Focus session and 1-hour Quiet (DND) status.
class IslandFocusSnapshot {
  final bool focusActive;
  final String focusLabel;
  final double focusProgress;
  final String focusButtonLabel;
  final bool dndActive;
  final String dndLabel;

  const IslandFocusSnapshot({
    this.focusActive = false,
    this.focusLabel = '',
    this.focusProgress = 0.0,
    this.focusButtonLabel = '',
    this.dndActive = false,
    this.dndLabel = '',
  });
}

/// Manages Sanctuary "Focus Until Next Prayer" (or 25m) sessions & 1-hour Quiet DND mode.
class WindowsIslandFocusService {
  final DateTime Function() _clock;
  DateTime? _focusEnd;
  int _focusTotalSec = 0;
  String _focusTargetName = '';
  int _quietUntilMs = 0;
  Timer? _tickTimer;
  Timer? _dndTimer;

  VoidCallback? onTick;
  void Function(String targetName)? onFocusCompleted;
  Future<void> Function(int quietUntilMs)? onQuietPersisted;

  WindowsIslandFocusService({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  bool get isFocusActive {
    final end = _focusEnd;
    return end != null && end.isAfter(_clock());
  }

  bool isQuietActive([DateTime? now]) =>
      _quietUntilMs > (now ?? _clock()).millisecondsSinceEpoch;

  int remainingQuietMinutes([DateTime? now]) {
    final diff = _quietUntilMs - (now ?? _clock()).millisecondsSinceEpoch;
    return diff <= 0 ? 0 : (diff / 60000).ceil();
  }

  /// Hydrates persisted quiet deadline on startup/config sync.
  void hydrateQuietUntil(int epochMillis) {
    _quietUntilMs = epochMillis;
    _dndTimer?.cancel();
    final remMs = _quietUntilMs - _clock().millisecondsSinceEpoch;
    if (remMs > 0) {
      _dndTimer = Timer(Duration(milliseconds: remMs + 50), () {
        _quietUntilMs = 0;
        unawaited(onQuietPersisted?.call(0));
        onTick?.call();
      });
    }
  }

  Future<void> toggleQuietOneHour() async {
    final active = isQuietActive();
    final nextMs =
        active ? 0 : _clock().add(const Duration(hours: 1)).millisecondsSinceEpoch;
    hydrateQuietUntil(nextMs);
    await onQuietPersisted?.call(nextMs);
    onTick?.call();
  }

  /// Starts a focus session ending 5m before [nextPrayerTime] (or 25m if < 10m away).
  void toggleFocus({DateTime? nextPrayerTime, String? nextPrayerName}) {
    if (isFocusActive) {
      stopFocus();
      return;
    }
    final now = _clock();
    final prepEnd = nextPrayerTime?.subtract(const Duration(minutes: 5));
    final usePrayerTarget = prepEnd != null && prepEnd.difference(now).inMinutes >= 5;
    final end = usePrayerTarget ? prepEnd : now.add(const Duration(minutes: 25));
    _focusEnd = end;
    _focusTotalSec = end.difference(now).inSeconds.clamp(60, 43200);
    _focusTargetName = usePrayerTarget ? (nextPrayerName ?? '') : '';

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 30), (_) => _handleTick());
    onTick?.call();
  }

  void stopFocus() {
    _focusEnd = null;
    _focusTotalSec = 0;
    _focusTargetName = '';
    _tickTimer?.cancel();
    _tickTimer = null;
    onTick?.call();
  }

  void _handleTick() {
    final end = _focusEnd;
    if (end == null) return;
    if (!end.isAfter(_clock())) {
      final completedTarget = _focusTargetName;
      stopFocus();
      onFocusCompleted?.call(completedTarget);
      return;
    }
    onTick?.call();
  }

  IslandFocusSnapshot snapshot({required bool isAr, String? nextPrayerName}) {
    final now = _clock();
    final dnd = isQuietActive(now);
    final dndMin = remainingQuietMinutes(now);
    final dndLabel = dnd
        ? (isAr ? '🔕 هدوء ($dndMin د)' : '🔕 Quiet (${dndMin}m)')
        : (isAr ? 'هدوء ساعة' : 'Quiet 1h');

    if (!isFocusActive) {
      final target = (nextPrayerName != null && nextPrayerName.isNotEmpty)
          ? (isAr ? 'تركيز حتى $nextPrayerName' : 'Focus til $nextPrayerName')
          : (isAr ? 'تركيز 25د' : 'Focus 25m');
      return IslandFocusSnapshot(
        focusButtonLabel: target,
        dndActive: dnd,
        dndLabel: dndLabel,
      );
    }

    final remSec = _focusEnd!.difference(now).inSeconds.clamp(0, _focusTotalSec);
    final mm = (remSec ~/ 60).toString().padLeft(2, '0');
    final ss = (remSec % 60).toString().padLeft(2, '0');
    final progress = _focusTotalSec > 0
        ? (1.0 - (remSec / _focusTotalSec)).clamp(0.0, 1.0)
        : 0.0;
    final prefix = _focusTargetName.isNotEmpty
        ? (isAr ? '⏱ حتى $_focusTargetName' : '⏱ Til $_focusTargetName')
        : (isAr ? '⏱ تركيز' : '⏱ Focus');

    return IslandFocusSnapshot(
      focusActive: true,
      focusLabel: '$prefix • $mm:$ss',
      focusProgress: progress,
      focusButtonLabel: isAr ? 'إنهاء التركيز' : 'Stop Focus',
      dndActive: dnd,
      dndLabel: dndLabel,
    );
  }

  void dispose() {
    _tickTimer?.cancel();
    _dndTimer?.cancel();
  }
}
