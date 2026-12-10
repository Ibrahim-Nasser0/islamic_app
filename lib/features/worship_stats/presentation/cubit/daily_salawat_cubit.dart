import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/daos/tasbeeh_dao.dart';

/// Tracks today's Salawat ("صلي على النبي ﷺ") count across Home Hero, Tasbeeh, and notifications.
class DailySalawatCubit extends Cubit<int> {
  static const _kDateKey = 'daily_salawat_date_key';
  static const _kCountKey = 'daily_salawat_count';

  final SharedPreferences? _prefs;
  final TasbeehDao? _tasbeehDao;

  DailySalawatCubit({
    SharedPreferences? prefs,
    TasbeehDao? tasbeehDao,
  })  : _prefs = prefs,
        _tasbeehDao = tasbeehDao,
        super(_readTodayCount(prefs, DateTime.now()));

  static String formatDateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static int _readTodayCount(SharedPreferences? prefs, DateTime now) {
    if (prefs == null) return 0;
    final today = formatDateKey(now);
    if (prefs.getString(_kDateKey) != today) return 0;
    return (prefs.getInt(_kCountKey) ?? 0).clamp(0, 1 << 30);
  }

  /// Refreshes today's Salawat count from storage (auto-resets on a new calendar day).
  void loadToday({DateTime? now}) {
    if (isClosed) return;
    emit(_readTodayCount(_prefs, now ?? DateTime.now()));
  }

  /// Increments today's Salawat count and optionally mirrors the delta into [TasbeehDao].
  Future<void> increment({
    int delta = 1,
    bool recordToTasbeehLog = true,
    DateTime? now,
  }) async {
    if (delta <= 0 || isClosed) return;
    final ref = now ?? DateTime.now();
    final today = formatDateKey(ref);
    final base = _prefs != null ? _readTodayCount(_prefs, ref) : state;
    final next = (base + delta).clamp(0, 1 << 30);
    emit(next);
    try {
      final prefs = _prefs;
      if (prefs != null) {
        await prefs.setString(_kDateKey, today);
        await prefs.setInt(_kCountKey, next);
      }
      if (recordToTasbeehLog) {
        await _tasbeehDao?.recordDailyLog(dateKey: today, tasbeehDelta: delta);
      }
    } catch (e) {
      debugPrint('[DailySalawatCubit] increment persistence failed: $e');
    }
  }
}
