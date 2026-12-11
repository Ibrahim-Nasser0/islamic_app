import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../presentation/cubit/worship_stats_cubit.dart';
import '../presentation/cubit/worship_stats_state.dart';
import 'widgets/desktop/worship_desktop_layout.dart';
import 'widgets/mobile/worship_mobile_layout.dart';
import 'widgets/tablet/worship_tablet_layout.dart';
import 'widgets/worship_dashboard_skeleton.dart';
import 'widgets/worship_khatma_progress_card.dart';
import 'widgets/worship_prayer_breakdown_card.dart';
import 'widgets/worship_today_balance_card.dart';

/// Personal worship statistics dashboard delegating layout to Mobile / Tablet / Desktop shells.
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
      ),
    );
  }
}
