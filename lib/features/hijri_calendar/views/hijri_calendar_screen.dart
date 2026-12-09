import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive_content_frame.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/hijri_calendar_cubit.dart';
import '../presentation/cubit/hijri_calendar_state.dart';
import 'widgets/hijri_month_grid.dart';
import 'widgets/hijri_month_header.dart';
import 'widgets/hijri_offset_picker.dart';
import 'widgets/selected_day_prayers_panel.dart';

/// Full-screen Hijri Calendar showing daily prayer times, Sunnah fasting & crescent offset.
class HijriCalendarScreen extends StatelessWidget {
  const HijriCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HijriCalendarCubit>()..loadInitial(),
      child: const _HijriCalendarView(),
    );
  }
}

class _HijriCalendarView extends StatelessWidget {
  const _HijriCalendarView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'hijri_calendar_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          BlocBuilder<HijriCalendarCubit, HijriCalendarState>(
            buildWhen: (prev, curr) => prev.hijriDayOffset != curr.hijriDayOffset,
            builder: (context, state) {
              return HijriOffsetPicker(
                currentOffset: state.hijriDayOffset,
                onChanged: (val) {
                  context.read<HijriCalendarCubit>().updateDayOffset(val);
                },
              );
            },
          ),
          Gap(8.w),
        ],
      ),
      body: BlocBuilder<HijriCalendarCubit, HijriCalendarState>(
        buildWhen: (p, c) =>
            p.isLoading != c.isLoading ||
            p.month != c.month ||
            p.selectedDay != c.selectedDay ||
            p.selectedSchedule != c.selectedSchedule ||
            p.isViewingToday != c.isViewingToday,
        builder: (context, state) {
          if (state.isLoading || state.month == null || state.selectedDay == null) {
            return Padding(
              padding: EdgeInsets.all(16.r),
              child: const CustomSkeleton(height: 360),
            );
          }

          final calendarCard = _CalendarGridCard(state: state);
          final prayersPanel = SelectedDayPrayersPanel(
            day: state.selectedDay!,
            schedule: state.selectedSchedule,
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 700;
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: ResponsiveContentFrame(
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: calendarCard),
                            Gap(16.w),
                            Expanded(flex: 5, child: prayersPanel),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            calendarCard,
                            Gap(16.h),
                            prayersPanel,
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CalendarGridCard extends StatelessWidget {
  final HijriCalendarState state;

  const _CalendarGridCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final cubit = context.read<HijriCalendarCubit>();

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: appColors.cardBorder, width: 0.9),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          HijriMonthHeader(
            month: state.month!,
            isViewingToday: state.isViewingToday,
            onPrevious: cubit.goToPreviousMonth,
            onNext: cubit.goToNextMonth,
            onJumpToToday: cubit.jumpToToday,
          ),
          Gap(16.h),
          HijriMonthGrid(
            month: state.month!,
            selectedDay: state.selectedDay,
            onSelectDay: cubit.selectDay,
          ),
          Gap(12.h),
          _CalendarLegendRow(appColors: appColors, primaryColor: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

class _CalendarLegendRow extends StatelessWidget {
  final AppThemeColors appColors;
  final Color primaryColor;
  const _CalendarLegendRow({required this.appColors, required this.primaryColor});

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 16.w,
        runSpacing: 6.h,
        children: [
          _LegendDot(color: appColors.accentGold, label: 'hijri_legend_sacred'.tr()),
          _LegendDot(color: primaryColor, label: 'hijri_legend_fasting'.tr()),
        ],
      );
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Gap(5.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5.sp, color: context.appColors.textSecondary),
            ),
          ),
        ],
      );
}
