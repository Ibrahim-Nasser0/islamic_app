import 'package:equatable/equatable.dart';

class PermissionReadinessState extends Equatable {
  final bool notificationsGranted;
  final bool locationGranted;
  final bool exactAlarmsGranted;
  final bool fullScreenIntentGranted;
  final bool batteryUnrestricted;
  final int scheduledDaysAhead;
  final int cachedDaysRemaining;
  final bool autoRenewActive;
  final bool infiniteCalculation;
  final bool isBusy;

  const PermissionReadinessState({
    this.notificationsGranted = false,
    this.locationGranted = false,
    this.exactAlarmsGranted = true,
    this.fullScreenIntentGranted = true,
    this.batteryUnrestricted = true,
    this.scheduledDaysAhead = 0,
    this.cachedDaysRemaining = 0,
    this.autoRenewActive = false,
    this.infiniteCalculation = false,
    this.isBusy = false,
  });

  int get missingCount => [
        notificationsGranted,
        locationGranted,
        exactAlarmsGranted,
        fullScreenIntentGranted,
        batteryUnrestricted,
      ].where((granted) => !granted).length;

  bool get isCoreReady => notificationsGranted && locationGranted;
  bool get isAllReady => missingCount == 0;
  bool get isAdhanOptimal =>
      notificationsGranted &&
      exactAlarmsGranted &&
      fullScreenIntentGranted &&
      batteryUnrestricted;

  PermissionReadinessState copyWith({
    bool? notificationsGranted,
    bool? locationGranted,
    bool? exactAlarmsGranted,
    bool? fullScreenIntentGranted,
    bool? batteryUnrestricted,
    int? scheduledDaysAhead,
    int? cachedDaysRemaining,
    bool? autoRenewActive,
    bool? infiniteCalculation,
    bool? isBusy,
  }) {
    return PermissionReadinessState(
      notificationsGranted: notificationsGranted ?? this.notificationsGranted,
      locationGranted: locationGranted ?? this.locationGranted,
      exactAlarmsGranted: exactAlarmsGranted ?? this.exactAlarmsGranted,
      fullScreenIntentGranted:
          fullScreenIntentGranted ?? this.fullScreenIntentGranted,
      batteryUnrestricted: batteryUnrestricted ?? this.batteryUnrestricted,
      scheduledDaysAhead: scheduledDaysAhead ?? this.scheduledDaysAhead,
      cachedDaysRemaining: cachedDaysRemaining ?? this.cachedDaysRemaining,
      autoRenewActive: autoRenewActive ?? this.autoRenewActive,
      infiniteCalculation: infiniteCalculation ?? this.infiniteCalculation,
      isBusy: isBusy ?? this.isBusy,
    );
  }

  @override
  List<Object?> get props => [
        notificationsGranted,
        locationGranted,
        exactAlarmsGranted,
        fullScreenIntentGranted,
        batteryUnrestricted,
        scheduledDaysAhead,
        cachedDaysRemaining,
        autoRenewActive,
        infiniteCalculation,
        isBusy,
      ];
}
