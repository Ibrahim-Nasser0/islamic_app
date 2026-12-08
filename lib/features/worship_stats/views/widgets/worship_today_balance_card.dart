import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_balance_ring.dart';

/// Displays today's worship balance gauge, active streak, and daily Dhikr/Quran totals.
class WorshipTodayBalanceCard extends StatelessWidget {
  final WorshipDashboardSummary summary;

  const WorshipTodayBalanceCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: appColors.cardBorder, width: 0.9),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final infoColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'worship_today_balance'.tr(),
                    style: TextStyle(
                      fontSize: 15.sp.clamp(14.0, 19.0),
                      fontWeight: FontWeight.bold,
                      color: appColors.textPrimary,
                    ),
                  ),
                  Gap(4.h),
                  Text(
                    'worship_today_prayers_count'.tr(namedArgs: {
                      'done': '${summary.todayCompletedPrayers.length}',
                    }),
                    style: TextStyle(
                      fontSize: 12.sp.clamp(11.5, 15.0),
                      color: appColors.textSecondary,
                    ),
                  ),
                  Gap(8.h),
                  Wrap(
                    spacing: 6.w.clamp(4.0, 10.0),
                    runSpacing: 4.h,
                    children: [
                      _MiniBadge(
                        icon: Icons.local_fire_department_rounded,
                        label: 'worship_streak_days'.tr(
                          namedArgs: {'days': '${summary.currentStreak}'},
                        ),
                        tint: appColors.accentGold,
                      ),
                      _MiniBadge(
                        icon: Icons.emoji_events_outlined,
                        label: 'worship_best_streak'.tr(
                          namedArgs: {'days': '${summary.bestStreak}'},
                        ),
                        tint: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              );

              if (constraints.maxWidth < 260) {
                return Column(
                  children: [
                    WorshipBalanceRing(progress: summary.todayBalanceScore),
                    Gap(12.h),
                    infoColumn,
                  ],
                );
              }
              return Row(
                children: [
                  WorshipBalanceRing(progress: summary.todayBalanceScore),
                  Gap(14.w.clamp(10.0, 18.0)),
                  Expanded(child: infoColumn),
                ],
              );
            },
          ),
          Gap(14.h),
          Row(
            children: [
              Expanded(
                child: WorshipMetricTile(
                  label: 'worship_tasbeeh_period'.tr(),
                  value: '${summary.windowTasbeehTotal}',
                  sub: 'worship_today_sub'.tr(
                    namedArgs: {'count': '${summary.todayTasbeeh}'},
                  ),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: WorshipMetricTile(
                  label: 'worship_azkar_period'.tr(),
                  value: '${summary.windowAzkarSessions}',
                  sub: _azkarTodayLabel(summary),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: WorshipMetricTile(
                  label: 'worship_quran_ayahs_period'.tr(),
                  value: '${summary.windowQuranAyahsTotal}',
                  sub: 'worship_today_sub'.tr(
                    namedArgs: {'count': '${summary.todayQuranAyahs}'},
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _azkarTodayLabel(WorshipDashboardSummary s) {
    final done = (s.morningAzkarDone ? 1 : 0) + (s.eveningAzkarDone ? 1 : 0);
    return 'worship_azkar_today_count'.tr(namedArgs: {'done': '$done'});
  }
}

class _MiniBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color tint;

  const _MiniBadge({
    required this.icon,
    required this.label,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w.clamp(6.0, 12.0),
        vertical: 3.h.clamp(2.0, 5.0),
      ),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5.sp.clamp(12.0, 16.0), color: tint),
          Gap(4.w.clamp(3.0, 6.0)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp.clamp(10.0, 14.0),
                fontWeight: FontWeight.w700,
                color: tint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
