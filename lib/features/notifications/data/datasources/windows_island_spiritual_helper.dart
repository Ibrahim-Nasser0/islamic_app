import 'dart:async';

import 'package:flutter/foundation.dart';

import 'windows_island_bridge.dart';
import 'windows_island_compact_payload.dart';

/// Snapshot of the currently active incomplete timed dhikr shown inside Dynamic Island.
class IslandAzkarSnapshot {
  final String header;
  final String text;
  final String compactSnippet;
  final String actionLabel;
  final double progress;

  const IslandAzkarSnapshot({
    required this.header,
    required this.text,
    required this.compactSnippet,
    required this.actionLabel,
    required this.progress,
  });
}

/// Spotlight banner payload for periodic Daily Hadith or Daily Wird Quran verse alerts.
class IslandSpiritualCard {
  final String alertType;
  final String title;
  final String subtitle;
  final String primaryAction;
  final String primaryLabel;
  final String secondaryAction;
  final String secondaryLabel;

  const IslandSpiritualCard({
    required this.alertType,
    required this.title,
    required this.subtitle,
    required this.primaryAction,
    required this.primaryLabel,
    required this.secondaryAction,
    required this.secondaryLabel,
  });
}

typedef AzkarSnapshotProvider = IslandAzkarSnapshot? Function({required bool isAr});
typedef SpiritualCardProvider = Future<IslandSpiritualCard?> Function({
  required bool preferHadith,
  required bool isAr,
});
typedef CompactExtrasProvider = WindowsIslandCompactExtras Function({
  required List<Map<String, dynamic>> prayerEntries,
  required bool isAr,
});

/// Manages periodic alternation between Daily Hadith and Daily Wird Quran verse spotlights.
class WindowsSpiritualSpotlightScheduler {
  final WindowsIslandBridge _island;
  Timer? _timer;
  bool _nextIsHadith = true;
  SpiritualCardProvider? cardProvider;

  WindowsSpiritualSpotlightScheduler(this._island);

  void configureSchedule({
    required bool enabled,
    required int intervalMinutes,
    required bool Function() isArProvider,
  }) {
    _timer?.cancel();
    _timer = null;
    if (!enabled) return;

    final safeMinutes = intervalMinutes.clamp(5, 240);
    _timer = Timer.periodic(Duration(minutes: safeMinutes), (_) {
      unawaited(triggerNow(isAr: isArProvider()));
    });
  }

  /// Shows the next spiritual card; returns `true` only when a card was actually displayed.
  Future<bool> triggerNow({required bool isAr, bool? forceHadith}) async {
    final provider = cardProvider;
    if (provider == null) return false;
    final preferHadith = forceHadith ?? _nextIsHadith;
    try {
      var card = await provider(preferHadith: preferHadith, isAr: isAr);
      card ??= await provider(preferHadith: !preferHadith, isAr: isAr);
      if (forceHadith == null) {
        _nextIsHadith = !_nextIsHadith;
      }
      if (card == null) return false;

      await _island.showAlert(
        alertType: card.alertType,
        title: card.title,
        subtitle: card.subtitle,
        primaryActionId: card.primaryAction,
        primaryLabel: card.primaryLabel,
        secondaryActionId: card.secondaryAction,
        secondaryLabel: card.secondaryLabel,
        autoDismissMs: 18000,
      );
      return true;
    } catch (e) {
      debugPrint('[WindowsSpiritualSpotlightScheduler] trigger failed: $e');
      return false;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
