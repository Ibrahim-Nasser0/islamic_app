import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/location_preference_service.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../domain/entities/seasonal_entities.dart';
import '../../domain/services/ramadan_imsakiyah_service.dart';
import '../../domain/services/seasonal_mode_service.dart';
import 'seasonal_state.dart';

class SeasonalCubit extends Cubit<SeasonalState> {
  final SettingsLocalDataSource? _settingsDs;
  final SeasonalModeService _modeService;
  final RamadanImsakiyahService _imsakiyahService;

  SeasonalCubit({
    SettingsLocalDataSource? settingsDs,
    SeasonalModeService modeService = const SeasonalModeService(),
    RamadanImsakiyahService? imsakiyahService,
  })  : _settingsDs = settingsDs,
        _modeService = modeService,
        _imsakiyahService = imsakiyahService ?? RamadanImsakiyahService(),
        super(const SeasonalState());

  Future<void> refresh({DateTime? now}) async {
    try {
      final offset = _settingsDs?.getHijriDayOffset() ?? 0;
      final pref = SeasonalModePreference.fromKey(
        _settingsDs?.getSeasonalModePreference() ?? 'auto',
      );
      final imsakMin = _settingsDs?.getImsakOffsetMinutes() ?? 10;
      final ref = now ?? DateTime.now();
      final res = _modeService.resolve(
        now: ref,
        hijriDayOffset: offset,
        preference: pref,
      );

      List<RamadanImsakiyahDay> monthDays = const [];
      RamadanImsakiyahDay? todayEntry;
      if (res.mode == SeasonalMode.ramadan) {
        final loc = await LocationPreferenceService.getFastCachedActiveLocation();
        monthDays = _imsakiyahService.generateMonth(
          hijriYear: res.hijriYear,
          latitude: loc.latitude,
          longitude: loc.longitude,
          locationNameAr: loc.nameAr,
          locationNameEn: loc.nameEn,
          hijriDayOffset: offset,
          imsakOffsetMinutes: imsakMin,
        );
        if (monthDays.isNotEmpty) {
          todayEntry = monthDays.firstWhere(
            (d) => d.ramadanDay == res.hijriDay,
            orElse: () => monthDays.first,
          );
        }
      }

      if (isClosed) return;
      emit(state.copyWith(
        resolution: res,
        preference: pref,
        imsakOffsetMinutes: imsakMin,
        imsakiyah: monthDays,
        todayRamadanDay: todayEntry,
        isLoading: false,
      ));
    } catch (e, stackTrace) {
      debugPrint('[SeasonalCubit] refresh failed: $e\n$stackTrace');
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> setPreference(SeasonalModePreference pref) async {
    await _settingsDs?.setSeasonalModePreference(pref.key);
    await refresh();
  }

  Future<void> setImsakOffsetMinutes(int minutes) async {
    await _settingsDs?.setImsakOffsetMinutes(minutes);
    await refresh();
  }

  void selectRamadanTab(int index) {
    if (index == state.ramadanTabIndex) return;
    emit(state.copyWith(ramadanTabIndex: index));
  }

  void toggleQadrItem(String id) {
    final next = Set<String>.from(state.checkedQadrIds);
    if (!next.remove(id)) next.add(id);
    emit(state.copyWith(checkedQadrIds: next));
  }

  void toggleEidItem(String id) {
    final next = Set<String>.from(state.checkedEidIds);
    if (!next.remove(id)) next.add(id);
    emit(state.copyWith(checkedEidIds: next));
  }

  void incrementTakbeer() {
    emit(state.copyWith(eidTakbeerCount: state.eidTakbeerCount + 1));
  }

  void resetTakbeer() {
    emit(state.copyWith(eidTakbeerCount: 0));
  }
}
