import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/location_preference_service.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../domain/entities/seasonal_entities.dart';
import '../../domain/repositories/seasonal_repository.dart';
import '../../domain/services/ramadan_imsakiyah_service.dart';
import '../../domain/services/seasonal_mode_service.dart';
import 'seasonal_state.dart';

class SeasonalCubit extends Cubit<SeasonalState> {
  final SeasonalRepository? _repository;
  final SeasonalModeService _modeService;
  final RamadanImsakiyahService _imsakiyahService;

  SeasonalCubit({
    SeasonalRepository? repository,
    SeasonalModeService modeService = const SeasonalModeService(),
    RamadanImsakiyahService? imsakiyahService,
  })  : _repository = repository,
        _modeService = modeService,
        _imsakiyahService = imsakiyahService ?? RamadanImsakiyahService(),
        super(const SeasonalState());

  Future<void> refresh({DateTime? now}) async {
    try {
      final prefs = _repository?.loadPreferences().fold(
        (failure) {
          debugPrint('[SeasonalCubit] Prefs read failed: ${failure.message}');
          return null;
        },
        (snap) => snap,
      );
      final offset = prefs?.hijriDayOffset ?? 0;
      final pref = prefs?.preference ?? SeasonalModePreference.auto;
      final imsakMin = prefs?.imsakOffsetMinutes ?? 10;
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
    final res = await _repository?.setPreference(pref);
    res?.fold(
      (f) => debugPrint('[SeasonalCubit] setPreference failed: ${f.message}'),
      (_) {},
    );
    await refresh();
  }

  Future<void> setImsakOffsetMinutes(int minutes) async {
    final res = await _repository?.setImsakOffsetMinutes(minutes);
    res?.fold(
      (f) => debugPrint('[SeasonalCubit] setImsakOffset failed: ${f.message}'),
      (_) {},
    );
    await refresh();
  }

  AudioReminderPrefs loadAudioPrefs() =>
      _repository?.loadAudioPrefs().fold(
        (f) {
          debugPrint('[SeasonalCubit] loadAudioPrefs failed: ${f.message}');
          return const AudioReminderPrefs();
        },
        (p) => p,
      ) ??
      const AudioReminderPrefs();

  Future<void> updateAudioPrefs(AudioReminderPrefs next) async {
    final res = await _repository?.saveAndSyncAudioPrefs(next);
    res?.fold(
      (f) => debugPrint('[SeasonalCubit] updateAudioPrefs failed: ${f.message}'),
      (_) {},
    );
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
