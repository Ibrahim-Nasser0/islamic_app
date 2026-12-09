import 'package:equatable/equatable.dart';

import '../../../home/data/datasources/hijri_occasions_catalog.dart';

/// Represents a single day cell in the Hijri monthly calendar grid.
class HijriCalendarDay extends Equatable {
  final DateTime gregorianDate;
  final int hijriDay;
  final int hijriMonth;
  final int hijriYear;
  final bool isToday;
  final List<HijriOccasion> occasions;

  const HijriCalendarDay({
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.isToday,
    required this.occasions,
  });

  bool get hasOccasion => occasions.isNotEmpty;

  bool get hasMajorOrSacred => occasions.any(
        (o) =>
            o.kind == HijriOccasionKind.majorSeason ||
            o.kind == HijriOccasionKind.sacredDay ||
            o.kind == HijriOccasionKind.whiteDays,
      );

  bool get hasWeeklyFasting => occasions.any(
        (o) => o.kind == HijriOccasionKind.weeklyFasting,
      );

  @override
  List<Object?> get props => [
        gregorianDate,
        hijriDay,
        hijriMonth,
        hijriYear,
        isToday,
        occasions,
      ];
}
