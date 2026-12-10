import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';

/// Compact instrument-cluster metric column inside the Worship Hero glass dock.
class WorshipMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String sub;

  const WorshipMetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.accentGold;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13.sp, color: gold),
                Gap(4.w),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5.sp.clamp(12.5, 16.5),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Gap(3.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5.sp.clamp(9.0, 11.5),
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.76),
            ),
          ),
          Gap(1.5.h),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8.8.sp.clamp(8.5, 11.0),
              color: gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
