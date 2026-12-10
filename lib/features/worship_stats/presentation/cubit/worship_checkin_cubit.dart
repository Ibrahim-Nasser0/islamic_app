import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/native/native_alarm_bridge_service.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../data/repositories/worship_summary_calculator.dart';
import '../../domain/repositories/worship_stats_repository.dart';

/// Home cubit tracking today's 5 Fard prayer check-ins & coordinating smart notification suppression.
class WorshipCheckinCubit extends Cubit<Set<PrayerType>> {
  final WorshipStatsRepository? _repository;
  final NativeAlarmBridgeService? _nativeBridge;

  WorshipCheckinCubit({
    WorshipStatsRepository? repository,
    NativeAlarmBridgeService? nativeBridge,
  })  : _repository = repository,
        _nativeBridge = nativeBridge,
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
    final nextDone = !optimistic.contains(type);
    if (nextDone) {
      optimistic.add(type);
    } else {
      optimistic.remove(type);
    }
    emit(optimistic);

    final key = WorshipSummaryCalculator.formatDateKey(now ?? DateTime.now());
    await _nativeBridge?.setPostPrayerSuppressed(
      dateKey: key,
      prayerKey: type.name,
      suppressed: nextDone,
    );

    if (repo == null) return;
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
