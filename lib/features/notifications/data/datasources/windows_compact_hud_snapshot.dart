/// Pure snapshot for the compact Windows Dynamic Island & System Tray tooltip.
class WindowsCompactHudSnapshot {
  final String prayerName;
  final String countdownText;
  final String timeText;
  final double progress;
  final String tooltip;
  final String openAppLabel;
  final String salawatLabel;

  const WindowsCompactHudSnapshot({
    required this.prayerName,
    required this.countdownText,
    required this.timeText,
    required this.progress,
    required this.tooltip,
    required this.openAppLabel,
    required this.salawatLabel,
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
      final t = DateTime.fromMillisecondsSinceEpoch(
        (e['epochMillis'] as num?)?.toInt() ?? 0,
      );
      if (t.isAfter(now)) {
        next = e;
        break;
      }
      prevTime = t;
    }
    if (next == null) return null;

    final nextTime = DateTime.fromMillisecondsSinceEpoch(
      (next['epochMillis'] as num).toInt(),
    );
    final rem = nextTime.difference(now);
    final hh = rem.inHours.toString().padLeft(2, '0');
    final mm = (rem.inMinutes % 60).toString().padLeft(2, '0');
    final name = isAr
        ? (next['nameAr']?.toString() ?? '')
        : (next['nameEn']?.toString() ?? '');
    final total = prevTime != null ? nextTime.difference(prevTime).inSeconds : 18000;
    final progress = total > 0 && prevTime != null
        ? (now.difference(prevTime).inSeconds / total).clamp(0.0, 1.0)
        : 0.0;
    final timeStr =
        '${nextTime.hour.toString().padLeft(2, '0')}:${nextTime.minute.toString().padLeft(2, '0')}';

    return WindowsCompactHudSnapshot(
      prayerName: name,
      countdownText: '$hh:$mm',
      timeText: timeStr,
      progress: progress,
      tooltip: isAr ? 'نُورَك • $name بعد $hh:$mm' : 'Noorak • $name in $hh:$mm',
      openAppLabel: isAr ? 'فتح نُورَك' : 'Open Noorak',
      salawatLabel: '+1 ﷺ',
    );
  }
}
