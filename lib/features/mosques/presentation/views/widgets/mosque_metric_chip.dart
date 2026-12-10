import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../domain/entities/mosque.dart';

/// Shared compact Sanctuary metric badge used on both Map floating card and List cards.
class MosqueMetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool allowEllipsis;

  const MosqueMetricChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.allowEllipsis = false,
  });

  static String formatDistance(Mosque mosque) => mosque.distanceBreakdown.isMeters
      ? 'distance_meters'.tr(namedArgs: {'meters': mosque.distanceBreakdown.value})
      : 'distance_kilometers'.tr(namedArgs: {'km': mosque.distanceBreakdown.value});

  static String displayName(Mosque mosque) =>
      mosque.name.isNotEmpty ? mosque.name : 'mosque_default_name'.tr();

  static String displayStreet(Mosque mosque) =>
      (mosque.street != null && mosque.street!.isNotEmpty)
          ? mosque.street!
          : 'mosque_nearby_fallback'.tr();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final textWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.sp.clamp(9.5, 12.5),
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.5.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: appColors.cardBorder, width: 0.65),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5.sp.clamp(10.5, 14.5), color: color),
          Gap(4.w),
          if (allowEllipsis) Flexible(child: textWidget) else textWidget,
        ],
      ),
    );
  }
}
