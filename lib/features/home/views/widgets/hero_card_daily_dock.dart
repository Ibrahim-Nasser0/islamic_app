import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/haptics.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';

/// Compact 3-column interactive dock: Today's Prayers, Live Salawat (+1), & Smart Time Anchor.
class HeroCardDailyDock extends StatelessWidget {
  final int completedPrayersCount;
  final int salawatCount;
  final IconData smartAnchorIcon;
  final String smartAnchorLabel;
  final String smartAnchorValue;
  final bool smartAnchorHighlight;
  final DayAtmosphere atmosphere;
  final VoidCallback? onWorshipTap;
  final VoidCallback? onSalawatTap;
  final VoidCallback? onSmartAnchorTap;

  const HeroCardDailyDock({
    super.key,
    required this.completedPrayersCount,
    required this.salawatCount,
    required this.smartAnchorIcon,
    required this.smartAnchorLabel,
    required this.smartAnchorValue,
    this.smartAnchorHighlight = false,
    required this.atmosphere,
    this.onWorshipTap,
    this.onSalawatTap,
    this.onSmartAnchorTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final allDone = completedPrayersCount >= 5;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.17), width: 0.8),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _DockCell(
                icon: allDone ? Icons.check_circle_rounded : FlutterIslamicIcons.solidPrayer,
                label: 'hero_prayers_today_label'.tr(),
                value: '$completedPrayersCount / 5',
                iconColor: accent,
                highlightValue: allDone,
                onTap: onWorshipTap,
              ),
            ),
            const _DockHairline(),
            Expanded(
              child: Semantics(
                button: onSalawatTap != null,
                label: 'hero_salawat_tap_semantics'.tr(namedArgs: {'count': '$salawatCount'}),
                child: _DockCell(
                  icon: FlutterIslamicIcons.solidMohammad,
                  label: 'hero_salawat_today_label'.tr(),
                  value: '$salawatCount',
                  badge: onSalawatTap != null ? '+1' : null,
                  iconColor: accent,
                  highlightValue: salawatCount > 0,
                  onTap: onSalawatTap,
                  useSelectionHaptic: true,
                ),
              ),
            ),
            const _DockHairline(),
            Expanded(
              child: _DockCell(
                icon: smartAnchorIcon,
                label: smartAnchorLabel,
                value: smartAnchorValue,
                iconColor: accent,
                highlightValue: smartAnchorHighlight,
                onTap: onSmartAnchorTap,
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
        width: 0.75,
        margin: EdgeInsets.symmetric(vertical: 9.h),
        color: Colors.white.withValues(alpha: 0.15),
      );
}

class _DockCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? badge;
  final Color iconColor;
  final bool highlightValue;
  final VoidCallback? onTap;
  final bool useSelectionHaptic;

  const _DockCell({
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
    required this.iconColor,
    this.highlightValue = false,
    this.onTap,
    this.useSelectionHaptic = false,
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 9.5.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12.5.sp.clamp(11.5, 15.0), color: iconColor),
              Gap(4.w.clamp(3.0, 5.5)),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.sp.clamp(9.5, 12.5), fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.80)),
                ),
              ),
            ],
          ),
          Gap(4.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13.5.sp.clamp(12.0, 15.5),
                    fontWeight: FontWeight.w800,
                    color: highlightValue ? iconColor : Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (badge != null) ...[
                  Gap(4.5.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(7.r),
                      border: Border.all(color: iconColor.withValues(alpha: 0.45), width: 0.65),
                    ),
                    child: Text(badge!, style: TextStyle(fontSize: 9.5.sp.clamp(8.5, 11.5), fontWeight: FontWeight.w800, color: iconColor)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return body;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          useSelectionHaptic ? AppHaptics.selection() : AppHaptics.light();
          onTap!();
        },
        borderRadius: BorderRadius.circular(13.r),
        child: body,
      ),
    );
  }
}
