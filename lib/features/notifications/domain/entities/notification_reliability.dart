import 'package:equatable/equatable.dart';

/// Strongly-typed snapshot of platform notification and background alarm reliability.
class NotificationReliability extends Equatable {
  final bool notifications;
  final bool exactAlarms;
  final bool batteryUnrestricted;
  final bool fullScreenIntent;

  const NotificationReliability({
    this.notifications = false,
    this.exactAlarms = false,
    this.batteryUnrestricted = false,
    this.fullScreenIntent = false,
  });

  const NotificationReliability.allGranted()
      : notifications = true,
        exactAlarms = true,
        batteryUnrestricted = true,
        fullScreenIntent = true;

  factory NotificationReliability.fromMap(Map<dynamic, dynamic> raw) {
    return NotificationReliability(
      notifications: raw['notifications'] == true,
      exactAlarms: raw['exactAlarms'] == true,
      batteryUnrestricted: raw['batteryUnrestricted'] == true,
      fullScreenIntent: raw['fullScreenIntent'] == true,
    );
  }

  bool get isOptimal =>
      notifications && exactAlarms && batteryUnrestricted && fullScreenIntent;

  Map<String, bool> toMap() => {
        'notifications': notifications,
        'exactAlarms': exactAlarms,
        'batteryUnrestricted': batteryUnrestricted,
        'fullScreenIntent': fullScreenIntent,
      };

  @override
  List<Object?> get props => [
        notifications,
        exactAlarms,
        batteryUnrestricted,
        fullScreenIntent,
      ];
}
