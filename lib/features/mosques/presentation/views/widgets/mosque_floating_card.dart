import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../domain/entities/mosque.dart';
import 'mosque_metric_chip.dart';

/// Sanctuary floating detail card for a selected mosque on the map.
class MosqueFloatingCard extends StatelessWidget {
  final Mosque mosque;
  final bool isNearest;
  final String? indexLabel;
  final VoidCallback onDirectionsPressed;
  final VoidCallback? onClose;

  const MosqueFloatingCard({
    super.key,
    required this.mosque,
    this.isNearest = false,
    this.indexLabel,
    required this.onDirectionsPressed,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: (isNearest ? appColors.accentGold : appColors.cardBorder)
                  .withValues(alpha: isNearest ? 0.52 : 0.9),
              width: isNearest ? 1.0 : 0.85,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 2.5.h,
                  color: isNearest ? appColors.accentGold : theme.colorScheme.primary,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    14.w.clamp(12.0, 18.0),
                    10.h.clamp(8.0, 12.0),
                    10.w.clamp(8.0, 14.0),
                    12.h.clamp(8.0, 13.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          OctagonalIconFrame(
                            size: 38,
                            active: isNearest,
                            child: Icon(
                              FlutterIslamicIcons.locationMosque,
                              size: 17.sp.clamp(15.0, 20.0),
                              color: isNearest ? AppColors.accentLight : appColors.accentGold,
                            ),
                          ),
                          Gap(10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        MosqueMetricChip.displayName(mosque),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.sp.clamp(13.5, 18.0),
                                        ),
                                      ),
                                    ),
                                    if (indexLabel != null) ...[
                                      Gap(6.w),
                                      Text(
                                        indexLabel!,
                                        style: TextStyle(
                                          fontSize: 10.sp.clamp(9.5, 12.5),
                                          fontWeight: FontWeight.w700,
                                          color: appColors.accentGold,
                                          fontFeatures: const [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Gap(2.h),
                                Text(
                                  MosqueMetricChip.displayStreet(mosque),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: appColors.textMuted,
                                    fontSize: 11.5.sp.clamp(10.5, 14.0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (onClose != null)
                            IconButton(
                              onPressed: () {
                                AppHaptics.light();
                                onClose!();
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 19.sp.clamp(17.0, 22.0),
                                color: appColors.textMuted,
                              ),
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            ),
                        ],
                      ),
                      Gap(9.h.clamp(6.0, 10.0)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (isNearest) ...[
                              MosqueMetricChip(icon: Icons.star_rounded, label: 'mosque_nearest'.tr(), color: appColors.accentGold),
                              Gap(6.w.clamp(5.0, 8.0)),
                            ],
                            MosqueMetricChip(icon: Icons.place_outlined, label: MosqueMetricChip.formatDistance(mosque), color: theme.colorScheme.primary),
                            Gap(6.w.clamp(5.0, 8.0)),
                            MosqueMetricChip(icon: Icons.directions_walk_rounded, label: 'walking_approx'.tr(namedArgs: {'time': '${mosque.walkingMinutes}'}), color: appColors.accentGold),
                            Gap(6.w.clamp(5.0, 8.0)),
                            MosqueMetricChip(icon: Icons.directions_car_rounded, label: 'driving_approx'.tr(namedArgs: {'time': '${mosque.drivingMinutes}'}), color: appColors.textSecondary),
                          ],
                        ),
                      ),
                      Gap(10.h.clamp(7.0, 11.0)),
                      CustomButton(
                        text: 'get_directions'.tr(),
                        icon: Icons.navigation_rounded,
                        height: 44.h.clamp(40.0, 46.0),
                        borderRadius: 13,
                        fontSize: 13.5.sp.clamp(12.0, 16.0),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
                        ),
                        borderColor: appColors.accentGold.withValues(alpha: 0.45),
                        borderWidth: 0.9,
                        textColor: AppColors.quranPage,
                        iconColor: AppColors.accentLight,
                        onPressed: onDirectionsPressed,
                      ).buttonAnimation(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const ManuscriptCorners(inset: 7, length: 9),
      ],
    );
  }
}
