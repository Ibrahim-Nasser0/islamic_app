import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../home/data/datasources/hijri_date_helper.dart';
import '../../domain/entities/hijri_calendar_day.dart';
import '../../domain/repositories/hijri_calendar_repository.dart';
import '../../domain/usecases/build_hijri_month_use_case.dart';
import 'hijri_calendar_state.dart';

class HijriCalendarCubit extends Cubit<HijriCalendarState> {
  final BuildHijriMonthUseCase _buildMonthUseCase;
  final HijriCalendarRepository _repository;

  HijriCalendarCubit({
    required BuildHijriMonthUseCase buildMonthUseCase,
    required HijriCalendarRepository repository,
  })  : _buildMonthUseCase = buildMonthUseCase,
        _repository = repository,
        super(const HijriCalendarState());

  Future<void> loadInitial({DateTime? nowOverride}) async {
    try {
      final offset = _repository.getHijriDayOffset().fold(
        (failure) {
          debugPrint('[HijriCalendarCubit] Offset read failed: ${failure.message}');
          return 0;
        },
        (v) => v,
      );
      final now = nowOverride ?? DateTime.now();
      final todayHijri = HijriDateHelper.getHijriDate(now, dayOffset: offset);

      await _loadMonth(
        year: todayHijri.year,
        month: todayHijri.month,
        selectHijriDay: todayHijri.day,
        dayOffset: offset,
        todayHijri: (
          year: todayHijri.year,
          month: todayHijri.month,
          day: todayHijri.day,
        ),
        nowOverride: now,
      );
    } catch (e, stackTrace) {
      debugPrint('[HijriCalendarCubit] loadInitial error: $e\n$stackTrace');
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    }
  }

  Future<void> goToPreviousMonth() async {
    final prevMonth = state.displayedMonth == 1 ? 12 : state.displayedMonth - 1;
    final prevYear = state.displayedMonth == 1
        ? state.displayedYear - 1
        : state.displayedYear;
    await _loadMonth(
      year: prevYear,
      month: prevMonth,
      selectHijriDay: 1,
      dayOffset: state.hijriDayOffset,
    );
  }

  Future<void> goToNextMonth() async {
    final nextMonth = state.displayedMonth == 12 ? 1 : state.displayedMonth + 1;
    final nextYear = state.displayedMonth == 12
        ? state.displayedYear + 1
        : state.displayedYear;
    await _loadMonth(
      year: nextYear,
      month: nextMonth,
      selectHijriDay: 1,
      dayOffset: state.hijriDayOffset,
    );
  }

  Future<void> selectDay(HijriCalendarDay day) async {
    if (day == state.selectedDay) return;
    try {
      final schedule = await _buildMonthUseCase.calculatePrayersForDay(
        gregorianDate: day.gregorianDate,
        hijriDayOffset: state.hijriDayOffset,
      );
      if (isClosed) return;
      emit(state.copyWith(
        selectedDay: day,
        selectedSchedule: schedule,
      ));
    } catch (e, stackTrace) {
      debugPrint('[HijriCalendarCubit] selectDay error: $e\n$stackTrace');
      if (!isClosed) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
    }
  }

  Future<void> jumpToToday() => loadInitial();

  Future<void> updateDayOffset(int offset) async {
    final result = await _repository.setHijriDayOffset(offset);
    result.fold(
      (failure) {
        debugPrint('[HijriCalendarCubit] updateDayOffset failed: ${failure.message}');
        if (!isClosed) emit(state.copyWith(errorMessage: failure.message));
      },
      (_) {},
    );
    await loadInitial();
  }

  Future<void> _loadMonth({
    required int year,
    required int month,
    required int selectHijriDay,
    required int dayOffset,
    ({int year, int month, int day})? todayHijri,
    DateTime? nowOverride,
  }) async {
    try {
      final builtMonth = _buildMonthUseCase.buildMonth(
        hijriYear: year,
        hijriMonth: month,
        dayOffset: dayOffset,
        todayOverride: nowOverride,
      );
      final safeDay = builtMonth.days.firstWhere(
        (d) => d.hijriDay == selectHijriDay,
        orElse: () => builtMonth.days.first,
      );
      final schedule = await _buildMonthUseCase.calculatePrayersForDay(
        gregorianDate: safeDay.gregorianDate,
        hijriDayOffset: dayOffset,
      );
      if (isClosed) return;
      emit(state.copyWith(
        todayHijriYear: todayHijri?.year ?? state.todayHijriYear,
        todayHijriMonth: todayHijri?.month ?? state.todayHijriMonth,
        todayHijriDay: todayHijri?.day ?? state.todayHijriDay,
        displayedYear: year,
        displayedMonth: month,
        hijriDayOffset: dayOffset,
        month: builtMonth,
        selectedDay: safeDay,
        selectedSchedule: schedule,
        isLoading: false,
      ));
    } catch (e, stackTrace) {
      debugPrint('[HijriCalendarCubit] _loadMonth error: $e\n$stackTrace');
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      }
    }
  }
}
