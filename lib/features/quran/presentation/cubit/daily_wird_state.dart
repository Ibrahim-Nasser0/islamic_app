import 'package:equatable/equatable.dart';
import '../../domain/entities/daily_wird_verse.dart';

class DailyWirdState extends Equatable {
  final DailyWirdSlice? slice;
  final int dailyCount;
  final bool isCompletedForCurrentBatch;
  final bool isLoading;
  final String? errorMessage;

  const DailyWirdState({
    this.slice,
    this.dailyCount = 5,
    this.isCompletedForCurrentBatch = false,
    this.isLoading = true,
    this.errorMessage,
  });

  DailyWirdState copyWith({
    DailyWirdSlice? slice,
    int? dailyCount,
    bool? isCompletedForCurrentBatch,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DailyWirdState(
      slice: slice ?? this.slice,
      dailyCount: dailyCount ?? this.dailyCount,
      isCompletedForCurrentBatch:
          isCompletedForCurrentBatch ?? this.isCompletedForCurrentBatch,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        slice,
        dailyCount,
        isCompletedForCurrentBatch,
        isLoading,
        errorMessage,
      ];
}
