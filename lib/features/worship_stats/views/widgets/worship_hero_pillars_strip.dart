import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_metric_tile.dart';

/// Daily 8-point balance breakdown pills + 2x2 period metrics inside [WorshipTodayBalanceCard].
class WorshipHeroDetailsSection extends StatelessWidget {
  final WorshipDashboardSummary summary;

  const WorshipHeroDetailsSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.accentGold;
    final azkarDoneToday =
        (summary.morningAzkarDone ? 1 : 0) + (summary.eveningAzkarDone ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            _PillarChip(
              label: 'worship_pillar_prayers'.tr(
                namedArgs: {'done': '${summary.todayCompletedPrayers.length}'},
              ),
              done: summary.todayCompletedPrayers.length == 5,
              partial: summary.todayCompletedPrayers.isNotEmpty,
            ),
            _PillarChip(
              label: 'worship_pillar_morning'.tr(),
              done: summary.morningAzkarDone,
            ),
            _PillarChip(
              label: 'worship_pillar_evening'.tr(),
              done: summary.eveningAzkarDone,
            ),
            _PillarChip(
              label: 'worship_pillar_wird'.tr(),
              done: summary.wirdDoneToday,
            ),
          ],
        ),
        Gap(12.h),
        Container(
          height: 0.8,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                gold.withValues(alpha: 0.45),
                Colors.transparent,
              ],
            ),
          ),
        ),
        Gap(12.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: WorshipMetricTile(
                  icon: FlutterIslamicIcons.tasbih2,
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
                  icon: FlutterIslamicIcons.solidPrayer,
                  label: 'worship_azkar_period'.tr(),
                  value: '${summary.windowAzkarSessions}',
                  sub: 'worship_azkar_today_count'.tr(
                    namedArgs: {'done': '$azkarDoneToday'},
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap(8.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: WorshipMetricTile(
                  icon: FlutterIslamicIcons.solidQuran2,
                  label: 'worship_quran_ayahs_period'.tr(),
                  value: '${summary.windowQuranAyahsTotal}',
                  sub: 'worship_today_sub'.tr(
                    namedArgs: {'count': '${summary.todayQuranAyahs}'},
                  ),
                ),
              ),
              Gap(8.w),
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
      ],
    );
  }
}

class _PillarChip extends StatelessWidget {
  final String label;
  final bool done;
  final bool partial;

  const _PillarChip({
    required this.label,
    required this.done,
    this.partial = false,
  });

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.accentGold;
    final active = done || partial;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: done
            ? gold.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: active ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(
          color: done
              ? gold.withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: active ? 0.22 : 0.12),
          width: 0.75,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : (partial ? Icons.timelapse_rounded : Icons.circle_outlined),
            size: 12.sp,
            color: done ? gold : Colors.white.withValues(alpha: active ? 0.85 : 0.52),
          ),
          Gap(4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5.sp.clamp(10.0, 13.0),
              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
              color: Colors.white.withValues(alpha: active ? 0.95 : 0.65),
            ),
          ),
        ],
      ),
    );
  }
}
