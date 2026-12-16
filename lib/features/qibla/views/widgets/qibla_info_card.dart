import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/qibla_data.dart';

/// Elevated HUD card providing live steering instructions and astronomical metrics.
class QiblaInfoCard extends StatelessWidget {
  final QiblaData data;

  const QiblaInfoCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAligned = data.isAligned;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final guidanceText = _resolveGuidanceText(data);
    final activeColor =
        isAligned ? appColors.statusSuccess : appColors.accentGold;
    final animDuration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 220);

    return Column(
      children: [
        Semantics(
          liveRegion: true,
          label: guidanceText,
          child: AnimatedContainer(
            duration: animDuration,
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: isAligned
                  ? appColors.statusSuccess.withValues(alpha: 0.10)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isAligned
                    ? appColors.statusSuccess
                    : appColors.accentGold.withValues(alpha: 0.35),
                width: 1.1,
              ),
              boxShadow: isAligned
                  ? [
                      BoxShadow(
                        color: appColors.statusSuccess.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : appColors.cardShadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedRotation(
                  turns: isAligned ? 0 : (data.offset > 0 ? 0.05 : -0.05),
                  duration: animDuration,
                  child: Icon(
                    isAligned
                        ? Icons.check_circle_rounded
                        : Icons.explore_rounded,
                    size: 22.sp,
                    color: activeColor,
                  ),
                ),
                Gap(10.w),
                Flexible(
                  child: Text(
                    guidanceText,
                    style: TextStyle(
                      fontSize: 14.sp.clamp(12.5, 16.5),
                      fontWeight: FontWeight.bold,
                      color: isAligned
                          ? appColors.statusSuccess
                          : theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        Gap(14.h),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'qibla_angle'.tr(),
                value: '${data.qiblaDirection.toStringAsFixed(1)}°',
                icon: Icons.near_me_rounded,
                theme: theme,
                appColors: appColors,
              ),
            ),
            Gap(10.w),
            Expanded(
              child: _buildMetricTile(
                title: 'distance_to_makkah'.tr(),
                value: 'km_unit'.tr(
                  namedArgs: {'count': data.distanceKm.toStringAsFixed(0)},
                ),
                icon: FlutterIslamicIcons.solidKaaba,
                theme: theme,
                appColors: appColors,
              ),
            ),
            Gap(10.w),
            Expanded(
              child: _buildMetricTile(
                title: 'compass_heading'.tr(),
                value: '${data.deviceHeading.toStringAsFixed(0)}°',
                icon: Icons.compass_calibration_rounded,
                theme: theme,
                appColors: appColors,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _resolveGuidanceText(QiblaData data) {
    if (data.isAligned) {
      return 'facing_qibla'.tr();
    }
    final degrees = data.offset.abs().toStringAsFixed(0);
    if (data.offset > 0) {
      return 'turn_right'.tr(namedArgs: {'deg': degrees});
    }
    return 'turn_left'.tr(namedArgs: {'deg': degrees});
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required ThemeData theme,
    required AppThemeColors appColors,
  }) {
    return Semantics(
      label: '$title: $value',
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: appColors.cardBorder, width: 0.8),
          boxShadow: appColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14.sp.clamp(13.0, 17.0), color: appColors.accentGold),
                Gap(5.w.clamp(4.0, 8.0)),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 10.5.sp.clamp(10.0, 12.5), color: appColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Gap(6.h.clamp(4.0, 8.0)),
            Text(
              value,
              style: TextStyle(
                fontSize: 15.sp.clamp(13.5, 18.0),
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
                letterSpacing: 0.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
