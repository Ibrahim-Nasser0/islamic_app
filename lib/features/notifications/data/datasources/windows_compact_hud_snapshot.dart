import 'windows_prayer_entry_reader.dart';

/// Pure snapshot for the compact Windows Dynamic Island & System Tray tooltip.
class WindowsCompactHudSnapshot {
  final String prayerName;
  final String countdownText;
  final String timeText;
  final double progress;
  final String tooltip;
  final String openAppLabel;
  final String salawatLabel;
  final int prevPrayerEpochMs;
  final int nextPrayerEpochMs;

  const WindowsCompactHudSnapshot({
    required this.prayerName,
    required this.countdownText,
    required this.timeText,
    required this.progress,
    required this.tooltip,
    required this.openAppLabel,
    required this.salawatLabel,
    this.prevPrayerEpochMs = 0,
    this.nextPrayerEpochMs = 0,
  });

  static WindowsCompactHudSnapshot? compute({
    required List<Map<String, dynamic>> entries,
    required DateTime now,
    required bool isAr,
  }) {
    if (entries.isEmpty) return null;
    Map<String, dynamic>? next;
    DateTime? prevTime;
    for (final e in entries) {
      final ms = WindowsPrayerEntryReader.epochMillis(e);
      if (ms <= 0) continue;
      final t = DateTime.fromMillisecondsSinceEpoch(ms);
      if (t.isAfter(now)) {
        next = e;
        break;
      }
      prevTime = t;
    }
    if (next == null) return null;

    final nextMs = WindowsPrayerEntryReader.epochMillis(next);
    if (nextMs <= 0) return null;
    final nextTime = DateTime.fromMillisecondsSinceEpoch(nextMs);
    final rem = nextTime.difference(now);
    final totalRemSec = rem.inSeconds < 0 ? 0 : rem.inSeconds;
    final hh = (totalRemSec ~/ 3600).toString().padLeft(2, '0');
    final mm = ((totalRemSec % 3600) ~/ 60).toString().padLeft(2, '0');
    final ss = (totalRemSec % 60).toString().padLeft(2, '0');
    final name = WindowsPrayerEntryReader.name(next, isAr: isAr);
    final prevMs = prevTime?.millisecondsSinceEpoch ?? (nextMs - 18000 * 1000);
    final total = prevTime != null ? nextTime.difference(prevTime).inSeconds : 18000;
    final progress = total > 0 && prevTime != null
        ? (now.difference(prevTime).inSeconds / total).clamp(0.0, 1.0)
        : 0.0;
    final hour12 = nextTime.hour % 12 == 0 ? 12 : nextTime.hour % 12;
    final period =
        nextTime.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    final timeStr =
        '${hour12.toString().padLeft(2, '0')}:${nextTime.minute.toString().padLeft(2, '0')} $period';

    return WindowsCompactHudSnapshot(
      prayerName: name,
      countdownText: '$hh:$mm:$ss',
      timeText: timeStr,
      progress: progress,
      tooltip: isAr ? 'نُورَك • $name بعد $hh:$mm' : 'Noorak • $name in $hh:$mm',
      openAppLabel: isAr ? 'فتح نُورَك' : 'Open Noorak',
      salawatLabel: '+1 ﷺ',
      prevPrayerEpochMs: prevMs,
      nextPrayerEpochMs: nextMs,
    );
  }
}
