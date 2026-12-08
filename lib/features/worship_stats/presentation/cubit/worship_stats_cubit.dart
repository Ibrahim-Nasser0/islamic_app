import 'package:bloc/bloc.dart';

import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../domain/repositories/worship_stats_repository.dart';
import 'worship_stats_state.dart';

class WorshipStatsCubit extends Cubit<WorshipStatsState> {
  final WorshipStatsRepository _repository;

  WorshipStatsCubit({required WorshipStatsRepository repository})
      : _repository = repository,
        super(const WorshipStatsState());

  Future<void> loadDashboard({int? windowDays, DateTime? now}) async {
    final targetWindow = windowDays ?? state.windowDays;
    if (state.summary.todayDateKey.isEmpty) {
      emit(state.copyWith(isLoading: true, windowDays: targetWindow));
    } else {
      emit(state.copyWith(windowDays: targetWindow));
    }

    final result = await _repository.getSummary(
      windowDays: targetWindow,
      now: now,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (summary) => emit(state.copyWith(
        isLoading: false,
        summary: summary,
      )),
    );
  }

  Future<void> switchWindow(int segmentIndex) async {
    final nextDays = segmentIndex == 0 ? 7 : 30;
    if (nextDays == state.windowDays) return;
    await loadDashboard(windowDays: nextDays);
  }

  Future<void> toggleTodayPrayer(PrayerType type) async {
    final key = state.summary.todayDateKey;
    if (key.isEmpty || type == PrayerType.sunrise) return;
    await _repository.togglePrayer(key, type);
    await loadDashboard();
  }

  Future<void> toggleTodayFasting() async {
    final key = state.summary.todayDateKey;
    if (key.isEmpty) return;
    await _repository.toggleFasting(key);
    await loadDashboard();
  }
}
