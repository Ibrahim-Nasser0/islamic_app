import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_metric_tile.dart';

/// Compact single-row daily pillars strip + unified 4-column frosted glass metrics dock.
class WorshipHeroDetailsSection extends StatelessWidget {
  final WorshipDashboardSummary summary;

  const WorshipHeroDetailsSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final azkarDoneToday =
        (summary.morningAzkarDone ? 1 : 0) + (summary.eveningAzkarDone ? 1 : 0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.8),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: WorshipMetricTile(
                icon: FlutterIslamicIcons.tasbih2,
                label: 'worship_tasbeeh_period'.tr(),
                value: '${summary.windowTasbeehTotal}',
                sub: 'worship_today_sub'.tr(namedArgs: {'count': '${summary.todayTasbeeh}'}),
              ),
            ),
            const _DockDivider(),
            Expanded(
              child: WorshipMetricTile(
                icon: FlutterIslamicIcons.solidPrayer,
                label: 'worship_azkar_period'.tr(),
                value: '${summary.windowAzkarSessions}',
                sub: 'worship_azkar_today_count'.tr(namedArgs: {'done': '$azkarDoneToday'}),
              ),
            ),
            const _DockDivider(),
            Expanded(
              child: WorshipMetricTile(
                icon: FlutterIslamicIcons.solidQuran2,
                label: 'worship_quran_ayahs_period'.tr(),
                value: '${summary.windowQuranAyahsTotal}',
                sub: 'worship_today_sub'.tr(namedArgs: {'count': '${summary.todayQuranAyahs}'}),
              ),
            ),
            const _DockDivider(),
            Expanded(
              child: WorshipMetricTile(
                icon: Icons.nights_stay_rounded,
                label: 'worship_fasting_period'.tr(),
                value: '${summary.windowFastingDays}',
                sub: summary.todayFastingDone
                    ? 'worship_fasting_today_on'.tr()
                    : 'worship_fasting_today_off'.tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sleek compact inline strip showing today's 4 worship balance pillars (prayers, azkar, wird).
class WorshipDailyPillarsRow extends StatelessWidget {
  final WorshipDashboardSummary summary;

  const WorshipDailyPillarsRow({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 5.w,
      runSpacing: 4.h,
      children: [
        _PillarDot(
          label: 'worship_pillar_prayers'.tr(
            namedArgs: {'done': '${summary.todayCompletedPrayers.length}'},
          ),
          done: summary.todayCompletedPrayers.length == 5,
          partial: summary.todayCompletedPrayers.isNotEmpty,
        ),
        _PillarDot(label: 'worship_pillar_morning'.tr(), done: summary.morningAzkarDone),
        _PillarDot(label: 'worship_pillar_evening'.tr(), done: summary.eveningAzkarDone),
        _PillarDot(label: 'worship_pillar_wird'.tr(), done: summary.wirdDoneToday),
      ],
    );
  }
}

class _DockDivider extends StatelessWidget {
  const _DockDivider();

  @override
  Widget build(BuildContext context) => Container(
        width: 0.7,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        color: Colors.white.withValues(alpha: 0.14),
      );
}

class _PillarDot extends StatelessWidget {
  final String label;
  final bool done;
  final bool partial;

  const _PillarDot({
    required this.label,
    required this.done,
    this.partial = false,
  });

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.accentGold;
    final active = done || partial;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.5.w, vertical: 2.5.h),
      decoration: BoxDecoration(
        color: done
            ? gold.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: active ? 0.11 : 0.05),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(
          color: done
              ? gold.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: active ? 0.2 : 0.1),
          width: 0.65,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : (partial ? Icons.timelapse_rounded : Icons.circle_outlined),
            size: 10.5.sp,
            color: done ? gold : Colors.white.withValues(alpha: active ? 0.85 : 0.5),
          ),
          Gap(3.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5.sp.clamp(9.0, 12.0),
              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
              color: Colors.white.withValues(alpha: active ? 0.95 : 0.65),
            ),
          ),
        ],
      ),
    );
  }
}
