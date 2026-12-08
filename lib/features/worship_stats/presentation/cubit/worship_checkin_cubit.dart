import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../data/repositories/worship_summary_calculator.dart';
import '../../domain/repositories/worship_stats_repository.dart';

/// Lightweight Home cubit tracking which of today's 5 Fard prayers are marked done.
class WorshipCheckinCubit extends Cubit<Set<PrayerType>> {
  final WorshipStatsRepository? _repository;

  WorshipCheckinCubit({WorshipStatsRepository? repository})
      : _repository = repository,
        super(const {});

  Future<void> loadToday({DateTime? now}) async {
    final repo = _repository;
    if (repo == null) return;
    final key = WorshipSummaryCalculator.formatDateKey(now ?? DateTime.now());
    final res = await repo.getCompletedPrayersForDate(key);
    if (isClosed) return;
    res.fold(
      (f) => debugPrint('[WorshipCheckinCubit] loadToday error: ${f.message}'),
      (done) => emit(done),
    );
  }

  Future<void> togglePrayer(PrayerType type, {DateTime? now}) async {
    if (type == PrayerType.sunrise) return;
    final repo = _repository;
    final optimistic = Set<PrayerType>.from(state);
    if (optimistic.contains(type)) {
      optimistic.remove(type);
    } else {
      optimistic.add(type);
    }
    emit(optimistic);

    if (repo == null) return;
    final key = WorshipSummaryCalculator.formatDateKey(now ?? DateTime.now());
    final res = await repo.togglePrayer(key, type);
    if (!isClosed) {
      res.fold(
        (f) {
          debugPrint('[WorshipCheckinCubit] togglePrayer error: ${f.message}');
          loadToday(now: now);
        },
        (_) {},
      );
    }
  }
}
