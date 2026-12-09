import '../../../../core/services/location_preference_service.dart';
import '../../../home/data/datasources/hijri_date_helper.dart';
import '../../../home/data/datasources/hijri_occasions_catalog.dart';
import '../../../home/data/datasources/prayer_calculation_service.dart';
import '../../../home/domain/entities/daily_prayer_schedule.dart';
import '../entities/hijri_calendar_day.dart';
import '../entities/hijri_calendar_month.dart';

/// Pure domain/application use case building a full Hijri month & day prayer schedules.
class BuildHijriMonthUseCase {
  final PrayerCalculationService _calculationService;

  BuildHijriMonthUseCase({PrayerCalculationService? calculationService})
      : _calculationService = calculationService ?? PrayerCalculationService();

  HijriCalendarMonth buildMonth({
    required int hijriYear,
    required int hijriMonth,
    required int dayOffset,
    DateTime? todayOverride,
  }) {
    final now = todayOverride ?? DateTime.now();
    final length = HijriDateHelper.getHijriMonthLength(
      hijriYear,
      hijriMonth,
      dayOffset: dayOffset,
    );
    final firstGregorian = HijriDateHelper.hijriToGregorian(
      hijriYear,
      hijriMonth,
      1,
      dayOffset: dayOffset,
    );
    // Saturday-first column index: Sat(6)->0, Sun(7)->1, Mon(1)->2 ... Fri(5)->6
    final leadingEmpty = (firstGregorian.weekday + 1) % 7;

    final days = List<HijriCalendarDay>.generate(length, (index) {
      final hDay = index + 1;
      final gDate = DateTime(
        firstGregorian.year,
        firstGregorian.month,
        firstGregorian.day + index,
        12,
      );
      final isToday = gDate.year == now.year &&
          gDate.month == now.month &&
          gDate.day == now.day;
      final occasions = HijriOccasionsCatalog.getOccasions(
        hMonth: hijriMonth,
        hDay: hDay,
        weekday: gDate.weekday,
      );
      return HijriCalendarDay(
        gregorianDate: gDate,
        hijriDay: hDay,
        hijriMonth: hijriMonth,
        hijriYear: hijriYear,
        isToday: isToday,
        occasions: occasions,
      );
    });

    return HijriCalendarMonth(
      hijriYear: hijriYear,
      hijriMonth: hijriMonth,
      monthNameAr: HijriDateHelper.monthNameAr(hijriMonth),
      monthNameEn: HijriDateHelper.monthNameEn(hijriMonth),
      gregorianSpanAr: HijriDateHelper.getGregorianSpanLabel(
        hijriYear,
        hijriMonth,
        locale: 'ar',
        dayOffset: dayOffset,
      ),
      gregorianSpanEn: HijriDateHelper.getGregorianSpanLabel(
        hijriYear,
        hijriMonth,
        locale: 'en',
        dayOffset: dayOffset,
      ),
      leadingEmptyCells: leadingEmpty,
      days: days,
    );
  }

  Future<DailyPrayerSchedule> calculatePrayersForDay({
    required DateTime gregorianDate,
    required int hijriDayOffset,
  }) async {
    final loc = await LocationPreferenceService.getFastCachedActiveLocation();
    return _calculationService.calculateSchedule(
      latitude: loc.latitude,
      longitude: loc.longitude,
      locationNameAr: loc.nameAr,
      locationNameEn: loc.nameEn,
      targetDate: gregorianDate,
      hijriDayOffset: hijriDayOffset,
    );
  }
}
