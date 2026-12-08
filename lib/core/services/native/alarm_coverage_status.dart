import 'package:equatable/equatable.dart';

/// Immutable diagnostics describing the native rolling alarm window and offline calculation state.
class AlarmCoverageStatus extends Equatable {
  final int scheduledDaysAhead;
  final int cachedDaysRemaining;
  final bool autoRenewActive;
  final bool infiniteCalculation;

  const AlarmCoverageStatus({
    this.scheduledDaysAhead = 0,
    this.cachedDaysRemaining = 0,
    this.autoRenewActive = false,
    this.infiniteCalculation = false,
  });

  factory AlarmCoverageStatus.fromMap(Map<dynamic, dynamic> raw) {
    return AlarmCoverageStatus(
      scheduledDaysAhead: (raw['scheduledDaysAhead'] as num?)?.toInt() ?? 0,
      cachedDaysRemaining: (raw['cachedDaysRemaining'] as num?)?.toInt() ?? 0,
      autoRenewActive: raw['autoRenewActive'] == true,
      infiniteCalculation: raw['infiniteCalculation'] == true,
    );
  }

  @override
  List<Object?> get props => [
        scheduledDaysAhead,
        cachedDaysRemaining,
        autoRenewActive,
        infiniteCalculation,
      ];
}
