import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme_colors.dart';

/// Kaaba directional pointer needle rendered cleanly over the astrolabe dial.
class QiblaCompassNeedle extends StatelessWidget {
  final AppThemeColors appColors;
  final bool isAligned;

  const QiblaCompassNeedle({
    super.key,
    required this.appColors,
    required this.isAligned,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        isAligned ? appColors.statusSuccess : appColors.accentGold;

    return SizedBox(
      width: 290.w,
      height: 290.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 22.h,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.navigation_rounded,
                  size: 26.sp,
                  color: activeColor,
                ),
                Container(
                  width: 3.5.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(2.r),
                    boxShadow: [
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.18),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 30.h,
            child: Container(
              width: 8.w,
              height: 22.h,
              decoration: BoxDecoration(
                color: appColors.textMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Center Kaaba emblem inside the astrolabe compass reflecting alignment state.
class QiblaKaabaJewel extends StatelessWidget {
  final AppThemeColors appColors;
  final bool isAligned;
  final bool disableAnimations;

  const QiblaKaabaJewel({
    super.key,
    required this.appColors,
    required this.isAligned,
    this.disableAnimations = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = isAligned ? appColors.statusSuccess : appColors.accentGold;

    return AnimatedContainer(
      duration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 260),
      width: 72.w,
      height: 72.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surface,
        border: Border.all(color: accent, width: isAligned ? 1.8 : 1.4),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isAligned ? 0.18 : 0.10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          FlutterIslamicIcons.solidKaaba,
          size: 30.sp,
          color: accent,
        ),
      ),
    );
  }
}
