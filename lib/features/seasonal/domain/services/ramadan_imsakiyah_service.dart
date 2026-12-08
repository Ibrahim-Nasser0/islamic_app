import '../../../home/data/datasources/hijri_date_helper.dart';
import '../../../home/data/datasources/prayer_calculation_service.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../entities/seasonal_entities.dart';

/// Pure astronomical Ramadan Imsakiya calculator supporting any Hijri year & moon offset.
class RamadanImsakiyahService {
  final PrayerCalculationService _calculationService;

  RamadanImsakiyahService({
    PrayerCalculationService? calculationService,
  }) : _calculationService = calculationService ?? PrayerCalculationService();

  List<RamadanImsakiyahDay> generateMonth({
    required int hijriYear,
    required double latitude,
    required double longitude,
    required String locationNameAr,
    required String locationNameEn,
    int hijriDayOffset = 0,
    int imsakOffsetMinutes = 10,
  }) {
    final safeImsak = imsakOffsetMinutes.clamp(5, 20);
    final length = HijriDateHelper.getHijriMonthLength(
      hijriYear,
      9,
      dayOffset: hijriDayOffset,
    );
    final firstG = HijriDateHelper.hijriToGregorian(
      hijriYear,
      9,
      1,
      dayOffset: hijriDayOffset,
    );

    final List<RamadanImsakiyahDay> days = [];
    for (int d = 0; d < length; d++) {
      final gDate = DateTime(firstG.year, firstG.month, firstG.day + d, 12);
      final nextG = DateTime(gDate.year, gDate.month, gDate.day + 1, 12);

      final todaySched = _calculationService.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        locationNameAr: locationNameAr,
        locationNameEn: locationNameEn,
        targetDate: gDate,
        hijriDayOffset: hijriDayOffset,
      );
      final nextSched = _calculationService.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        locationNameAr: locationNameAr,
        locationNameEn: locationNameEn,
        targetDate: nextG,
        hijriDayOffset: hijriDayOffset,
      );

      final fajr = _find(todaySched.prayers, PrayerType.fajr);
      final dhuhr = _find(todaySched.prayers, PrayerType.dhuhr);
      final asr = _find(todaySched.prayers, PrayerType.asr);
      final maghrib = _find(todaySched.prayers, PrayerType.maghrib);
      final isha = _find(todaySched.prayers, PrayerType.isha);
      final nextFajr = _find(nextSched.prayers, PrayerType.fajr);

      final nightSpan = nextFajr.difference(maghrib);
      final lastThirdStart = nextFajr.subtract(
        Duration(seconds: (nightSpan.inSeconds / 3).round()),
      );

      days.add(
        RamadanImsakiyahDay(
          ramadanDay: d + 1,
          gregorianDate: gDate,
          imsak: fajr.subtract(Duration(minutes: safeImsak)),
          fajr: fajr,
          dhuhr: dhuhr,
          asr: asr,
          maghrib: maghrib,
          isha: isha,
          lastThirdStart: lastThirdStart,
        ),
      );
    }
    return days;
  }

  static DateTime _find(List<PrayerTimeEntry> prayers, PrayerType type) {
    return prayers.firstWhere((p) => p.type == type, orElse: () => prayers.first).time;
  }
}
