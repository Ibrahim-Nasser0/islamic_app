import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/haptics.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';

/// Optional warm pill highlighting today's Islamic occasion, Sunnah fasting, or Friday.
class HeroOccasionPill extends StatelessWidget {
  final String label;
  final DayAtmosphere atmosphere;
  final VoidCallback? onTap;

  const HeroOccasionPill({
    super.key,
    required this.label,
    required this.atmosphere,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap == null ? null : () { AppHaptics.light(); onTap!(); },
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: atmosphere.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999.r),
              border: Border.all(color: atmosphere.accentColor.withValues(alpha: 0.4), width: 0.75),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 12.sp, color: atmosphere.accentColor),
                Gap(5.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.95)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact 3-column frosted glass dock showing Sunrise, Last Third of Night, and Today's Prayers.
class HeroCardDailyDock extends StatelessWidget {
  final String sunriseTime;
  final String lastThirdTime;
  final int completedPrayersCount;
  final DayAtmosphere atmosphere;
  final VoidCallback? onWorshipTap;

  const HeroCardDailyDock({
    super.key,
    required this.sunriseTime,
    required this.lastThirdTime,
    required this.completedPrayersCount,
    required this.atmosphere,
    this.onWorshipTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final allDone = completedPrayersCount >= 5;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 0.75),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _DailyDockItem(icon: Icons.wb_twilight_rounded, label: 'hero_sunrise_label'.tr(), value: sunriseTime, iconColor: accent),
            ),
            const _DockHairline(),
            Expanded(
              child: _DailyDockItem(icon: Icons.nights_stay_rounded, label: 'hero_last_third_label'.tr(), value: lastThirdTime, iconColor: accent),
            ),
            const _DockHairline(),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onWorshipTap == null ? null : () { AppHaptics.light(); onWorshipTap!(); },
                  borderRadius: BorderRadius.circular(14.r),
                  child: _DailyDockItem(
                    icon: allDone ? Icons.check_circle_rounded : FlutterIslamicIcons.solidPrayer,
                    label: 'hero_prayers_today_label'.tr(),
                    value: '$completedPrayersCount / 5',
                    iconColor: accent,
                    highlightValue: allDone,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockHairline extends StatelessWidget {
  const _DockHairline();
  @override
  Widget build(BuildContext context) => Container(
        width: 0.7,
        margin: EdgeInsets.symmetric(vertical: 8.h),
        color: Colors.white.withValues(alpha: 0.14),
      );
}

class _DailyDockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final bool highlightValue;

  const _DailyDockItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 7.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11.5.sp, color: iconColor),
              Gap(4.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5.sp.clamp(9.0, 11.5), fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.72)),
                ),
              ),
            ],
          ),
          Gap(2.5.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.sp.clamp(11.0, 14.5),
                fontWeight: FontWeight.w800,
                color: highlightValue ? iconColor : Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
