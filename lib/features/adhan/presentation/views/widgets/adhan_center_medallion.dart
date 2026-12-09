import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../models/adhan_atmosphere.dart';

/// Center medallion emblem for [AdhanVisualizerWave] showing live status dot.
class AdhanCenterMedallion extends StatelessWidget {
  final bool isPlaying;

  const AdhanCenterMedallion({super.key, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.w,
      height: 100.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(
          color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.55),
          width: 1.6.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.graphic_eq_rounded : Icons.mosque_rounded,
              size: 36.sp,
              color: AdhanAtmosphere.goldBright,
            ),
            Gap(4.h),
            Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPlaying
                    ? AdhanAtmosphere.activeEmerald
                    : AdhanAtmosphere.mutedSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
