import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

/// Immutable navigation payload for opening [AdhanScreen].
class AdhanArgs extends Equatable {
  final String prayerKey;
  final String prayerName;
  final DateTime prayerTime;
  final int? notificationId;

  const AdhanArgs({
    required this.prayerKey,
    required this.prayerName,
    required this.prayerTime,
    this.notificationId,
  });

  /// Resolves a localized display title even when payloads omit `prayerName`.
  String resolveDisplayName() {
    if (prayerName.trim().isNotEmpty) return prayerName;
    const validKeys = {'fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'};
    final normalized = prayerKey.toLowerCase().trim();
    return validKeys.contains(normalized) ? normalized.tr() : 'prayer'.tr();
  }

  static AdhanArgs resolve({AdhanArgs? explicit, Object? routeArgs}) {
    if (explicit != null) return explicit;
    if (routeArgs is AdhanArgs) return routeArgs;
    if (routeArgs is Map<String, dynamic>) return AdhanArgs.fromMap(routeArgs);
    if (routeArgs is String) return AdhanArgs.fromPayload(routeArgs);
    return AdhanArgs(
      prayerKey: 'fajr',
      prayerName: '',
      prayerTime: DateTime.now(),
    );
  }

  factory AdhanArgs.fromMap(Map<String, dynamic> map) {
    DateTime time;
    final rawTime = map['prayerTime'];
    if (rawTime is DateTime) {
      time = rawTime;
    } else if (rawTime is String) {
      time = DateTime.tryParse(rawTime) ?? DateTime.now();
    } else {
      time = DateTime.now();
    }

    return AdhanArgs(
      prayerKey: (map['prayerKey'] as String?)?.trim().isNotEmpty == true
          ? map['prayerKey'] as String
          : 'fajr',
      prayerName: map['prayerName'] as String? ?? '',
      prayerTime: time,
      notificationId: map['notificationId'] as int?,
    );
  }

  factory AdhanArgs.fromPayload(String payload) {
    // Format: 'adhan:$prayerKey:$prayerName:$id:${prayerTime.toIso8601String()}'
    final parts = payload.split(':');
    final key = parts.length > 1 && parts[1].isNotEmpty ? parts[1] : 'fajr';
    final name = parts.length > 2 ? parts[2] : '';
    int? notifId;
    String timeStr = '';
    if (parts.length > 4 && int.tryParse(parts[3]) != null) {
      notifId = int.parse(parts[3]);
      timeStr = parts.sublist(4).join(':');
    } else if (parts.length > 3) {
      timeStr = parts.sublist(3).join(':');
    }
    final time = DateTime.tryParse(timeStr) ?? DateTime.now();

    return AdhanArgs(
      prayerKey: key,
      prayerName: name,
      prayerTime: time,
      notificationId: notifId,
    );
  }

  @override
  List<Object?> get props => [prayerKey, prayerName, prayerTime, notificationId];
}
