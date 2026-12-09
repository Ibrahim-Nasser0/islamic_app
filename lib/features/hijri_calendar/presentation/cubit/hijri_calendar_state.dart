import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/daily_prayer_schedule.dart';
import '../../domain/entities/hijri_calendar_day.dart';
import '../../domain/entities/hijri_calendar_month.dart';

class HijriCalendarState extends Equatable {
  final int todayHijriYear;
  final int todayHijriMonth;
  final int todayHijriDay;
  final int displayedYear;
  final int displayedMonth;
  final int hijriDayOffset;
  final HijriCalendarMonth? month;
  final HijriCalendarDay? selectedDay;
  final DailyPrayerSchedule? selectedSchedule;
  final bool isLoading;
  final String? errorMessage;

  const HijriCalendarState({
    this.todayHijriYear = 1448,
    this.todayHijriMonth = 1,
    this.todayHijriDay = 1,
    this.displayedYear = 1448,
    this.displayedMonth = 1,
    this.hijriDayOffset = 0,
    this.month,
    this.selectedDay,
    this.selectedSchedule,
    this.isLoading = true,
    this.errorMessage,
  });

  bool get isViewingToday =>
      displayedYear == todayHijriYear &&
      displayedMonth == todayHijriMonth &&
      selectedDay?.hijriDay == todayHijriDay;

  HijriCalendarState copyWith({
    int? todayHijriYear,
    int? todayHijriMonth,
    int? todayHijriDay,
    int? displayedYear,
    int? displayedMonth,
    int? hijriDayOffset,
    HijriCalendarMonth? month,
    HijriCalendarDay? selectedDay,
    DailyPrayerSchedule? selectedSchedule,
    bool? isLoading,
    String? errorMessage,
  }) {
    return HijriCalendarState(
      todayHijriYear: todayHijriYear ?? this.todayHijriYear,
      todayHijriMonth: todayHijriMonth ?? this.todayHijriMonth,
      todayHijriDay: todayHijriDay ?? this.todayHijriDay,
      displayedYear: displayedYear ?? this.displayedYear,
      displayedMonth: displayedMonth ?? this.displayedMonth,
      hijriDayOffset: hijriDayOffset ?? this.hijriDayOffset,
      month: month ?? this.month,
      selectedDay: selectedDay ?? this.selectedDay,
      selectedSchedule: selectedSchedule ?? this.selectedSchedule,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        todayHijriYear,
        todayHijriMonth,
        todayHijriDay,
        displayedYear,
        displayedMonth,
        hijriDayOffset,
        month,
        selectedDay,
        selectedSchedule,
        isLoading,
        errorMessage,
      ];
}
