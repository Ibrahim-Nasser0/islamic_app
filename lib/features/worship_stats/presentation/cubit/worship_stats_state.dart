import 'package:equatable/equatable.dart';

import '../../domain/entities/worship_dashboard_summary.dart';

class WorshipStatsState extends Equatable {
  final int windowDays;
  final WorshipDashboardSummary summary;
  final bool isLoading;
  final String? errorMessage;

  const WorshipStatsState({
    this.windowDays = 30,
    this.summary = const WorshipDashboardSummary(todayDateKey: ''),
    this.isLoading = true,
    this.errorMessage,
  });

  WorshipStatsState copyWith({
    int? windowDays,
    WorshipDashboardSummary? summary,
    bool? isLoading,
    String? errorMessage,
  }) {
    return WorshipStatsState(
      windowDays: windowDays ?? this.windowDays,
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [windowDays, summary, isLoading, errorMessage];
}
