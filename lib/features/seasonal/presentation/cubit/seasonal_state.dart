import 'package:equatable/equatable.dart';

import '../../domain/entities/seasonal_entities.dart';

class SeasonalState extends Equatable {
  final SeasonalResolution resolution;
  final SeasonalModePreference preference;
  final int imsakOffsetMinutes;
  final List<RamadanImsakiyahDay> imsakiyah;
  final RamadanImsakiyahDay? todayRamadanDay;
  final Set<String> checkedQadrIds;
  final Set<String> checkedEidIds;
  final int eidTakbeerCount;
  final int ramadanTabIndex; // 0 = Imsakiyah, 1 = Last 10
  final bool isLoading;

  const SeasonalState({
    this.resolution = const SeasonalResolution(
      mode: SeasonalMode.standard,
      hijriYear: 1448,
      hijriMonth: 1,
      hijriDay: 1,
    ),
    this.preference = SeasonalModePreference.auto,
    this.imsakOffsetMinutes = 10,
    this.imsakiyah = const [],
    this.todayRamadanDay,
    this.checkedQadrIds = const {},
    this.checkedEidIds = const {},
    this.eidTakbeerCount = 0,
    this.ramadanTabIndex = 0,
    this.isLoading = false,
  });

  SeasonalMode get mode => resolution.mode;
  bool get isSeasonalActive => resolution.mode != SeasonalMode.standard;

  SeasonalState copyWith({
    SeasonalResolution? resolution,
    SeasonalModePreference? preference,
    int? imsakOffsetMinutes,
    List<RamadanImsakiyahDay>? imsakiyah,
    RamadanImsakiyahDay? todayRamadanDay,
    Set<String>? checkedQadrIds,
    Set<String>? checkedEidIds,
    int? eidTakbeerCount,
    int? ramadanTabIndex,
    bool? isLoading,
  }) {
    return SeasonalState(
      resolution: resolution ?? this.resolution,
      preference: preference ?? this.preference,
      imsakOffsetMinutes: imsakOffsetMinutes ?? this.imsakOffsetMinutes,
      imsakiyah: imsakiyah ?? this.imsakiyah,
      todayRamadanDay: todayRamadanDay ?? this.todayRamadanDay,
      checkedQadrIds: checkedQadrIds ?? this.checkedQadrIds,
      checkedEidIds: checkedEidIds ?? this.checkedEidIds,
      eidTakbeerCount: eidTakbeerCount ?? this.eidTakbeerCount,
      ramadanTabIndex: ramadanTabIndex ?? this.ramadanTabIndex,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        resolution,
        preference,
        imsakOffsetMinutes,
        imsakiyah,
        todayRamadanDay,
        checkedQadrIds,
        checkedEidIds,
        eidTakbeerCount,
        ramadanTabIndex,
        isLoading,
      ];
}
