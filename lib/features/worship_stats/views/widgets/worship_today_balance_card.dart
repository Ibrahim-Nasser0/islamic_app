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

/// Compact Celestial Sanctuary Hero Card pairing animated balance gauge, pillars, streaks & glass dock.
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
          borderRadius: BorderRadius.circular(20.r),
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
            width: 0.95,
          ),
          boxShadow: [
            BoxShadow(
              color: appColors.emeraldBevelBottom.withValues(alpha: 0.16),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19.r),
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
                color: appColors.accentGold.withValues(alpha: 0.38),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        WorshipBalanceRing(progress: summary.todayBalanceScore),
                        Gap(12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'worship_today_balance'.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.sp.clamp(13.5, 18.0),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Gap(4.h),
                              Wrap(
                                spacing: 10.w,
                                runSpacing: 2.h,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _InlineStreakStat(
                                    icon: Icons.local_fire_department_rounded,
                                    label: 'worship_streak_days'.tr(
                                      namedArgs: {'days': '${summary.currentStreak}'},
                                    ),
                                    color: appColors.accentGold,
                                  ),
                                  _InlineStreakStat(
                                    icon: Icons.emoji_events_outlined,
                                    label: 'worship_best_streak'.tr(
                                      namedArgs: {'days': '${summary.bestStreak}'},
                                    ),
                                    color: Colors.white.withValues(alpha: 0.82),
                                  ),
                                ],
                              ),
                              Gap(7.h),
                              WorshipDailyPillarsRow(summary: summary),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Gap(11.h),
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

class _InlineStreakStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InlineStreakStat({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: color),
          Gap(3.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp.clamp(10.0, 13.5),
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      );
}
