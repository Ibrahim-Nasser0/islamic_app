import '../../../home/data/datasources/hijri_date_helper.dart';
import '../entities/seasonal_entities.dart';

/// Determines whether Ramadan or Eid mode is active automatically or via Settings preview.
class SeasonalModeService {
  const SeasonalModeService();

  SeasonalResolution resolve({
    DateTime? now,
    int hijriDayOffset = 0,
    SeasonalModePreference preference = SeasonalModePreference.auto,
  }) {
    final current = now ?? DateTime.now();
    final hijri = HijriDateHelper.getHijriDate(
      current,
      dayOffset: hijriDayOffset,
    );

    if (preference == SeasonalModePreference.standard) {
      return SeasonalResolution(
        mode: SeasonalMode.standard,
        hijriYear: hijri.year,
        hijriMonth: hijri.month,
        hijriDay: hijri.day,
      );
    }

    if (preference == SeasonalModePreference.ramadanPreview) {
      final ramadanYear = hijri.month > 9 ? hijri.year + 1 : hijri.year;
      return SeasonalResolution(
        mode: SeasonalMode.ramadan,
        hijriYear: ramadanYear,
        hijriMonth: 9,
        hijriDay: hijri.month == 9 ? hijri.day : 1,
        isPreview: hijri.month != 9,
      );
    }

    if (preference == SeasonalModePreference.eidFitrPreview) {
      return SeasonalResolution(
        mode: SeasonalMode.eidAlFitr,
        hijriYear: hijri.year,
        hijriMonth: 10,
        hijriDay: 1,
        isPreview: !(hijri.month == 10 && hijri.day <= 3),
      );
    }

    if (preference == SeasonalModePreference.eidAdhaPreview) {
      return SeasonalResolution(
        mode: SeasonalMode.eidAlAdha,
        hijriYear: hijri.year,
        hijriMonth: 12,
        hijriDay: 10,
        isPreview: !(hijri.month == 12 && hijri.day >= 10 && hijri.day <= 13),
      );
    }

    // Automatic Hijri date resolution
    if (hijri.month == 9) {
      return SeasonalResolution(
        mode: SeasonalMode.ramadan,
        hijriYear: hijri.year,
        hijriMonth: hijri.month,
        hijriDay: hijri.day,
      );
    }
    if (hijri.month == 10 && hijri.day >= 1 && hijri.day <= 3) {
      return SeasonalResolution(
        mode: SeasonalMode.eidAlFitr,
        hijriYear: hijri.year,
        hijriMonth: hijri.month,
        hijriDay: hijri.day,
      );
    }
    if (hijri.month == 12 && hijri.day >= 10 && hijri.day <= 13) {
      return SeasonalResolution(
        mode: SeasonalMode.eidAlAdha,
        hijriYear: hijri.year,
        hijriMonth: hijri.month,
        hijriDay: hijri.day,
      );
    }

    return SeasonalResolution(
      mode: SeasonalMode.standard,
      hijriYear: hijri.year,
      hijriMonth: hijri.month,
      hijriDay: hijri.day,
    );
  }
}
