import 'package:equatable/equatable.dart';

import 'hijri_calendar_day.dart';

/// Complete Hijri month grid model including Gregorian cross-reference spans.
class HijriCalendarMonth extends Equatable {
  final int hijriYear;
  final int hijriMonth;
  final String monthNameAr;
  final String monthNameEn;
  final String gregorianSpanAr;
  final String gregorianSpanEn;
  final int leadingEmptyCells;
  final List<HijriCalendarDay> days;

  const HijriCalendarMonth({
    required this.hijriYear,
    required this.hijriMonth,
    required this.monthNameAr,
    required this.monthNameEn,
    required this.gregorianSpanAr,
    required this.gregorianSpanEn,
    required this.leadingEmptyCells,
    required this.days,
  });

  @override
  List<Object?> get props => [
        hijriYear,
        hijriMonth,
        monthNameAr,
        monthNameEn,
        gregorianSpanAr,
        gregorianSpanEn,
        leadingEmptyCells,
        days,
      ];
}
