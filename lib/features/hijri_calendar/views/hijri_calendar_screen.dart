import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/hijri_calendar_cubit.dart';
import '../presentation/cubit/hijri_calendar_state.dart';
import 'widgets/desktop/hijri_desktop_layout.dart';
import 'widgets/hijri_offset_picker.dart';
import 'widgets/mobile/hijri_mobile_layout.dart';
import 'widgets/tablet/hijri_tablet_layout.dart';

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
          Gap(8.w.clamp(6.0, 12.0)),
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
          if (state.isLoading ||
              state.month == null ||
              state.selectedDay == null) {
            return ResponsiveContentFrame(
              padding: EdgeInsets.all(16.r.clamp(12.0, 24.0)),
              child: const CustomSkeleton(height: 360),
            );
          }

          return AdaptiveLayoutBuilder.tiered(
            mobile: AdaptiveTierSlot.all(
              (ctx, constraints, spec) =>
                  HijriMobileLayout(state: state, spec: spec),
            ),
            tablet: AdaptiveTierSlot.all(
              (ctx, constraints, spec) =>
                  HijriTabletLayout(state: state, spec: spec),
            ),
            desktop: AdaptiveTierSlot.all(
              (ctx, constraints, spec) =>
                  HijriDesktopLayout(state: state, spec: spec),
            ),
          );
        },
      ),
    );
  }
}
