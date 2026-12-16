import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../presentation/cubit/hijri_calendar_cubit.dart';
import '../../presentation/cubit/hijri_calendar_state.dart';
import 'hijri_month_grid.dart';
import 'hijri_month_header.dart';

/// Shared responsive Hijri month calendar grid card with sacred/fasting legend.
class HijriCalendarGridCard extends StatelessWidget {
  final HijriCalendarState state;

  const HijriCalendarGridCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final cubit = context.read<HijriCalendarCubit>();

    return Container(
      padding: EdgeInsets.all(14.r.clamp(12.0, 18.0)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r.clamp(16.0, 24.0)),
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
          Gap(16.h.clamp(12.0, 20.0)),
          HijriMonthGrid(
            month: state.month!,
            selectedDay: state.selectedDay,
            onSelectDay: cubit.selectDay,
          ),
          Gap(12.h.clamp(10.0, 16.0)),
          _CalendarLegendRow(
            appColors: appColors,
            primaryColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _CalendarLegendRow extends StatelessWidget {
  final AppThemeColors appColors;
  final Color primaryColor;

  const _CalendarLegendRow({
    required this.appColors,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 16.w.clamp(12.0, 22.0),
        runSpacing: 6.h.clamp(4.0, 8.0),
        children: [
          _LegendDot(
            color: appColors.accentGold,
            label: 'hijri_legend_sacred'.tr(),
          ),
          _LegendDot(
            color: primaryColor,
            label: 'hijri_legend_fasting'.tr(),
          ),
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
            width: 7.r.clamp(6.0, 9.0),
            height: 7.r.clamp(6.0, 9.0),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Gap(5.w.clamp(4.0, 8.0)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp.clamp(10.0, 13.0),
                color: context.appColors.textSecondary,
              ),
            ),
          ),
        ],
      );
}
