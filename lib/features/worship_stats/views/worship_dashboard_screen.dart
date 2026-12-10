import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive_content_frame.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_segmented_control.dart';
import '../presentation/cubit/worship_stats_cubit.dart';
import '../presentation/cubit/worship_stats_state.dart';
import 'widgets/worship_dashboard_skeleton.dart';
import 'widgets/worship_khatma_progress_card.dart';
import 'widgets/worship_prayer_breakdown_card.dart';
import 'widgets/worship_today_balance_card.dart';

/// Personal worship statistics dashboard tracking prayers, rhythm, Azkar, Tasbeeh, and Khatma.
class WorshipDashboardScreen extends StatelessWidget {
  const WorshipDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WorshipStatsCubit>()..loadDashboard(),
      child: const _WorshipDashboardView(),
    );
  }
}

class _WorshipDashboardView extends StatelessWidget {
  const _WorshipDashboardView();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'worship_dashboard_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: appColors.accentGold),
            iconSize: 21.sp,
            tooltip: 'retry'.tr(),
            onPressed: () {
              AppHaptics.light();
              context.read<WorshipStatsCubit>().loadDashboard();
            },
          ),
        ],
      ),
      body: BlocBuilder<WorshipStatsCubit, WorshipStatsState>(
        buildWhen: (p, c) =>
            p.isLoading != c.isLoading ||
            p.windowDays != c.windowDays ||
            p.summary != c.summary ||
            p.errorMessage != c.errorMessage,
        builder: (context, state) {
          if (state.isLoading) return const WorshipDashboardSkeleton();

          final cubit = context.read<WorshipStatsCubit>();
          if (state.errorMessage != null && state.summary.todayDateKey.isEmpty) {
            return WorshipDashboardErrorView(
              message: state.errorMessage,
              onRetry: cubit.loadDashboard,
            );
          }

          final balanceCard = WorshipTodayBalanceCard(summary: state.summary);
          final breakdownCard = WorshipPrayerBreakdownCard(
            summary: state.summary,
            onTogglePrayer: cubit.toggleTodayPrayer,
            onToggleFasting: cubit.toggleTodayFasting,
          );
          final khatmaCard =
              WorshipKhatmaProgressCard(khatma: state.summary.khatma);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 840;
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: ResponsiveContentFrame(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocSelector<WorshipStatsCubit, WorshipStatsState, int>(
                        selector: (s) => s.windowDays == 7 ? 0 : 1,
                        builder: (_, selectedSegment) => CustomSegmentedControl(
                          options: [
                            'worship_window_weekly'.tr(),
                            'worship_window_monthly'.tr(),
                          ],
                          selectedIndex: selectedSegment,
                          onValueChanged: cubit.switchWindow,
                        ),
                      ),
                      Gap(14.h),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  balanceCard,
                                  Gap(14.h),
                                  khatmaCard,
                                ],
                              ),
                            ),
                            Gap(16.w),
                            Expanded(child: breakdownCard),
                          ],
                        )
                      else ...[
                        balanceCard,
                        Gap(14.h),
                        breakdownCard,
                        Gap(14.h),
                        khatmaCard,
                      ],
                      Gap(20.h),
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
