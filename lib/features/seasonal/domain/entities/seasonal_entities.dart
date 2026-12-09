import 'package:equatable/equatable.dart';

enum SeasonalMode { standard, ramadan, eidAlFitr, eidAlAdha }

enum SeasonalModePreference {
  auto('auto', 'seasonal_pref_auto'),
  ramadanPreview('ramadan', 'seasonal_pref_ramadan'),
  eidFitrPreview('eid_fitr', 'seasonal_pref_eid_fitr'),
  eidAdhaPreview('eid_adha', 'seasonal_pref_eid_adha'),
  standard('standard', 'seasonal_pref_off');

  final String key;
  final String labelKey;

  const SeasonalModePreference(this.key, this.labelKey);

  static SeasonalModePreference fromKey(String raw) {
    return SeasonalModePreference.values.firstWhere(
      (p) => p.key == raw,
      orElse: () => SeasonalModePreference.auto,
    );
  }
}

class SeasonalResolution extends Equatable {
  final SeasonalMode mode;
  final int hijriYear;
  final int hijriMonth;
  final int hijriDay;
  final bool isPreview;

  const SeasonalResolution({
    required this.mode,
    required this.hijriYear,
    required this.hijriMonth,
    required this.hijriDay,
    this.isPreview = false,
  });

  @override
  List<Object?> get props => [mode, hijriYear, hijriMonth, hijriDay, isPreview];
}

class RamadanImsakiyahDay extends Equatable {
  final int ramadanDay;
  final DateTime gregorianDate;
  final DateTime imsak;
  final DateTime fajr;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime lastThirdStart;

  const RamadanImsakiyahDay({
    required this.ramadanDay,
    required this.gregorianDate,
    required this.imsak,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.lastThirdStart,
  });

  bool get isLastTen => ramadanDay >= 21;
  bool get isOddNight => ramadanDay >= 21 && ramadanDay.isOdd;

  @override
  List<Object?> get props => [
        ramadanDay,
        gregorianDate,
        imsak,
        fajr,
        dhuhr,
        asr,
        maghrib,
        isha,
        lastThirdStart,
      ];
}

class SeasonalChecklistItem extends Equatable {
  final String id;
  final String titleAr;
  final String titleEn;
  final String? arabicNote;

  const SeasonalChecklistItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    this.arabicNote,
  });

  String titleFor(String lang) => lang == 'ar' ? titleAr : titleEn;

  @override
  List<Object?> get props => [id, titleAr, titleEn, arabicNote];
}
