import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive.dart';
import '../../presentation/cubit/worship_stats_cubit.dart';
import '../../presentation/cubit/worship_stats_state.dart';
import 'desktop/worship_desktop_layout.dart';
import 'mobile/worship_mobile_layout.dart';
import 'tablet/worship_tablet_layout.dart';
import 'worship_dashboard_skeleton.dart';
import 'worship_khatma_progress_card.dart';
import 'worship_prayer_breakdown_card.dart';
import 'worship_today_balance_card.dart';

/// Shared adaptive Worship Dashboard body reusable in both pushed screen & Home nav tab.
class WorshipDashboardBody extends StatelessWidget {
  const WorshipDashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorshipStatsCubit, WorshipStatsState>(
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

        return AdaptiveLayoutBuilder.tiered(
          mobile: AdaptiveTierSlot.all(
            (_, _, spec) => WorshipMobileLayout(
              balanceCard: balanceCard,
              breakdownCard: breakdownCard,
              khatmaCard: khatmaCard,
              spec: spec,
            ),
          ),
          tablet: AdaptiveTierSlot.all(
            (_, _, spec) => WorshipTabletLayout(
              balanceCard: balanceCard,
              breakdownCard: breakdownCard,
              khatmaCard: khatmaCard,
              spec: spec,
            ),
          ),
          desktop: AdaptiveTierSlot.all(
            (_, _, spec) => WorshipDesktopLayout(
              balanceCard: balanceCard,
              breakdownCard: breakdownCard,
              khatmaCard: khatmaCard,
              spec: spec,
            ),
          ),
        );
      },
    );
  }
}
