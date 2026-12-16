import '../../../home/domain/entities/prayer_time_entry.dart';
import 'windows_prayer_entry_reader.dart';

/// Computes dynamic Pre-Adhan (10m) and Post-Adhan Grace (20m) live activity states.
class WindowsLiveHudSnapshot {
  final bool preAdhanActive;
  final String preAdhanLabel;
  final bool prayerGraceActive;
  final String prayerGraceTitle;
  final String prayerGraceActionLabel;
  final String graceDateKey;
  final String gracePrayerKey;
  final DateTime? nextPrayerTime;
  final String nextPrayerName;

  const WindowsLiveHudSnapshot({
    this.preAdhanActive = false,
    this.preAdhanLabel = '',
    this.prayerGraceActive = false,
    this.prayerGraceTitle = '',
    this.prayerGraceActionLabel = '',
    this.graceDateKey = '',
    this.gracePrayerKey = '',
    this.nextPrayerTime,
    this.nextPrayerName = '',
  });

  static WindowsLiveHudSnapshot compute({
    required List<Map<String, dynamic>> entries,
    required DateTime now,
    required bool isAr,
    Set<PrayerType> completedToday = const {},
  }) {
    Map<String, dynamic>? next;
    Map<String, dynamic>? prev;
    for (final e in entries) {
      final ms = WindowsPrayerEntryReader.epochMillis(e);
      if (ms <= 0) continue;
      final t = DateTime.fromMillisecondsSinceEpoch(ms);
      if (t.isAfter(now)) {
        next = e;
        break;
      }
      prev = e;
    }

    var preActive = false;
    var preLabel = '';
    DateTime? nextAt;
    var nextName = '';
    final nextMs = next != null ? WindowsPrayerEntryReader.epochMillis(next) : 0;
    if (next != null && nextMs > 0) {
      nextAt = DateTime.fromMillisecondsSinceEpoch(nextMs);
      nextName = WindowsPrayerEntryReader.name(next, isAr: isAr);
      final sec = nextAt.difference(now).inSeconds;
      if (sec > 0 && sec <= 600) {
        preActive = true;
        final mm = (sec ~/ 60).toString().padLeft(2, '0');
        final ss = (sec % 60).toString().padLeft(2, '0');
        preLabel = isAr ? '$nextName خلال $mm:$ss • استعد' : '$nextName in $mm:$ss • Prepare';
      }
    }

    var graceActive = false;
    var graceTitle = '';
    var graceAction = '';
    var graceDate = '';
    var graceKey = '';
    final prevMs = prev != null ? WindowsPrayerEntryReader.epochMillis(prev) : 0;
    if (prev != null && prevMs > 0 && !preActive) {
      final prevKey = prev['prayerKey']?.toString() ?? '';
      final prevType = PrayerType.values.where((p) => p.name == prevKey).firstOrNull;
      final prevAt = DateTime.fromMillisecondsSinceEpoch(prevMs);
      final elapsedMin = now.difference(prevAt).inMinutes;
      final isFard = prevType != null && prevType != PrayerType.sunrise;
      if (isFard && elapsedMin >= 0 && elapsedMin <= 20 && !completedToday.contains(prevType)) {
        graceActive = true;
        final pName = WindowsPrayerEntryReader.name(prev, isAr: isAr);
        graceTitle = isAr ? 'وقت صلاة $pName الآن' : '$pName Prayer Window';
        graceAction = isAr ? 'صلّيت ✓' : 'Prayed ✓';
        graceKey = prevKey;
        graceDate = WindowsPrayerEntryReader.dateKey(prev, prevAt);
      }
    }

    return WindowsLiveHudSnapshot(
      preAdhanActive: preActive,
      preAdhanLabel: preLabel,
      prayerGraceActive: graceActive,
      prayerGraceTitle: graceTitle,
      prayerGraceActionLabel: graceAction,
      graceDateKey: graceDate,
      gracePrayerKey: graceKey,
      nextPrayerTime: nextAt,
      nextPrayerName: nextName,
    );
  }
}
