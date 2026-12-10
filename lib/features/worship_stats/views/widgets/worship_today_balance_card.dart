import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../settings/presentation/views/widgets/settings_hero_painter.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_balance_ring.dart';
import 'worship_hero_pillars_strip.dart';

/// Celestial Sanctuary Hero Card showing animated balance gauge, streaks, daily pillars, and metrics.
class WorshipTodayBalanceCard extends StatelessWidget {
  final WorshipDashboardSummary summary;

  const WorshipTodayBalanceCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final dir = Directionality.of(context);
    final deepStop =
        Color.lerp(appColors.emeraldBevelBottom, Colors.black, 0.28) ??
            appColors.emeraldBevelBottom;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.r),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              appColors.emeraldBevelTop,
              appColors.emeraldBevelBottom,
              deepStop,
            ],
          ),
          border: Border.all(
            color: appColors.accentGold.withValues(alpha: 0.42),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: appColors.emeraldBevelBottom.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21.r),
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: SettingsHeroPainter(
                      goldColor: appColors.accentGold,
                      textDirection: dir,
                    ),
                  ),
                ),
              ),
              ManuscriptCorners(
                color: appColors.accentGold.withValues(alpha: 0.42),
              ),
              Padding(
                padding: EdgeInsets.all(16.r),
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
                                fontSize: 16.sp.clamp(14.5, 20.0),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Gap(4.h),
                            Text(
                              'worship_today_prayers_count'.tr(namedArgs: {
                                'done': '${summary.todayCompletedPrayers.length}',
                              }),
                              style: TextStyle(
                                fontSize: 12.sp.clamp(11.0, 14.5),
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                            Gap(9.h),
                            Wrap(
                              spacing: 6.w.clamp(4.0, 10.0),
                              runSpacing: 5.h,
                              children: [
                                _HeroStreakBadge(
                                  icon: Icons.local_fire_department_rounded,
                                  label: 'worship_streak_days'.tr(
                                    namedArgs: {'days': '${summary.currentStreak}'},
                                  ),
                                  accent: appColors.accentGold,
                                ),
                                _HeroStreakBadge(
                                  icon: Icons.emoji_events_outlined,
                                  label: 'worship_best_streak'.tr(
                                    namedArgs: {'days': '${summary.bestStreak}'},
                                  ),
                                  accent: Colors.white.withValues(alpha: 0.9),
                                ),
                              ],
                            ),
                          ],
                        );

                        if (constraints.maxWidth < 250) {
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
                    WorshipHeroDetailsSection(summary: summary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStreakBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _HeroStreakBadge({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w.clamp(6.0, 12.0),
        vertical: 4.h.clamp(3.0, 5.0),
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 0.7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5.sp.clamp(12.0, 16.0), color: accent),
          Gap(4.w.clamp(3.0, 6.0)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp.clamp(10.0, 13.5),
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
