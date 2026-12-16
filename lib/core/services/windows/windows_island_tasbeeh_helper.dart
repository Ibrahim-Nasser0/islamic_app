import 'package:flutter/foundation.dart';

import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../database/daos/tasbeeh_dao.dart';

/// Quick Tasbeeh & Salawat clicker snapshot displayed in Island Tab 1.
class IslandTasbeehSnapshot {
  final String formula;
  final String countText;
  final double progress;
  final String actionLabel;

  const IslandTasbeehSnapshot({
    this.formula = '',
    this.countText = '0 / 33',
    this.progress = 0.0,
    this.actionLabel = '+1',
  });
}

/// Manages 4 instant Tasbeeh/Salawat formulas directly inside the Dynamic Island.
class WindowsIslandTasbeehHelper {
  static const List<({String ar, String en, int target})> _presets = [
    (ar: 'سبحان الله', en: 'SubhanAllah', target: 33),
    (ar: 'الحمد لله', en: 'Alhamdulillah', target: 33),
    (ar: 'أستغفر الله', en: 'Astaghfirullah', target: 33),
    (ar: 'صلِّ على محمد ﷺ', en: 'Salawat ﷺ', target: 10),
  ];

  final DailySalawatCubit? _salawatCubit;
  final TasbeehDao? _tasbeehDao;
  final List<int> _sessionCounts = [0, 0, 0];
  int _formulaIndex = 0;

  WindowsIslandTasbeehHelper({
    DailySalawatCubit? salawatCubit,
    TasbeehDao? tasbeehDao,
  })  : _salawatCubit = salawatCubit,
        _tasbeehDao = tasbeehDao;

  int get formulaIndex => _formulaIndex;

  void switchFormula() => _formulaIndex = (_formulaIndex + 1) % _presets.length;

  /// Increments the active formula (or Salawat preset directly via hotkey).
  Future<void> step({bool forceSalawat = false}) async {
    final idx = forceSalawat ? 3 : _formulaIndex;
    if (idx == 3) {
      try {
        await _salawatCubit?.increment();
      } catch (e) {
        debugPrint('[WindowsIslandTasbeehHelper] salawat increment error: $e');
      }
      return;
    }

    _sessionCounts[idx] = _sessionCounts[idx] + 1;
    final dao = _tasbeehDao;
    if (dao != null) {
      try {
        await dao.recordDailyLog(
          dateKey: DailySalawatCubit.formatDateKey(DateTime.now()),
          tasbeehDelta: 1,
        );
      } catch (e) {
        debugPrint('[WindowsIslandTasbeehHelper] recordDailyLog error: $e');
      }
    }
  }

  IslandTasbeehSnapshot snapshot({required bool isAr}) {
    final preset = _presets[_formulaIndex];
    final formula = isAr ? preset.ar : preset.en;
    if (_formulaIndex == 3) {
      final total = _salawatCubit?.state ?? 0;
      final mod = total % preset.target;
      return IslandTasbeehSnapshot(
        formula: formula,
        countText: '$total ﷺ',
        progress: mod == 0 && total > 0 ? 1.0 : (mod / preset.target),
        actionLabel: '+1 ﷺ',
      );
    }

    final raw = _sessionCounts[_formulaIndex];
    final cycle = raw % preset.target;
    final display = raw > 0 && cycle == 0 ? preset.target : cycle;
    return IslandTasbeehSnapshot(
      formula: formula,
      countText: '$display / ${preset.target}',
      progress: (display / preset.target).clamp(0.0, 1.0),
      actionLabel: isAr ? '+1 تسبيح' : '+1 Count',
    );
  }
}
