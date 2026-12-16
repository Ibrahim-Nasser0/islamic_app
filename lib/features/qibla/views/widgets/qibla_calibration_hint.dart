import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';

/// Hint container recommending phone motion to calibrate compass sensor
class QiblaCalibrationHint extends StatelessWidget {
  final bool hasCompass;

  const QiblaCalibrationHint({super.key, required this.hasCompass});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16.w.clamp(12.0, 20.0),
        vertical: 12.h.clamp(10.0, 14.0),
      ),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14.r.clamp(12.0, 16.0)),
        border: Border.all(
          color: appColors.cardBorder.withValues(alpha: 0.5),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32.w.clamp(28.0, 36.0),
            height: 32.w.clamp(28.0, 36.0),
            decoration: BoxDecoration(
              color: appColors.badgeBackground,
              borderRadius: BorderRadius.circular(8.r.clamp(7.0, 10.0)),
            ),
            child: Icon(
              hasCompass
                  ? Icons.screen_rotation_rounded
                  : Icons.info_outline_rounded,
              size: 18.sp.clamp(16.0, 21.0),
              color: appColors.accentGold,
            ),
          ),
          Gap(12.w.clamp(10.0, 14.0)),
          Expanded(
            child: Text(
              hasCompass
                  ? 'calibrate_compass'.tr()
                  : 'no_compass_sensor'.tr(),
              style: TextStyle(
                fontSize: 11.5.sp.clamp(11.0, 14.0),
                fontWeight: FontWeight.w500,
                color: appColors.textMuted,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
