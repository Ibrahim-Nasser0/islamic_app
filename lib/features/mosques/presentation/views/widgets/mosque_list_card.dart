import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../home/views/widgets/home_staggered_entry.dart';
import '../../../domain/entities/mosque.dart';
import 'mosque_metric_chip.dart';

/// Sanctuary Mosque List Card with Nearest spotlight, octagonal crest, & clear directions button.
class MosqueListCard extends StatelessWidget {
  final Mosque mosque;
  final bool isNearest;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  const MosqueListCard({
    super.key,
    required this.mosque,
    this.isNearest = false,
    required this.onTap,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.5.h),
      child: TactilePressScale(
        builder: (context, onHighlight) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isNearest ? appColors.accentGold.withValues(alpha: 0.55) : appColors.cardBorder,
              width: isNearest ? 1.05 : 0.85,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isNearest) Container(height: 2.5.h, color: appColors.accentGold),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onHighlightChanged: onHighlight,
                    onTap: () {
                      AppHaptics.light();
                      onTap();
                    },
                    child: Padding(
                      padding: EdgeInsets.all(13.r),
                      child: Row(
                        children: [
                          OctagonalIconFrame(
                            size: 40,
                            active: isNearest,
                            child: Icon(
                              FlutterIslamicIcons.locationMosque,
                              size: 18.sp.clamp(16.0, 21.0),
                              color: isNearest ? AppColors.accentLight : appColors.accentGold,
                            ),
                          ),
                          Gap(12.w),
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
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.sp.clamp(13.0, 17.0),
                                        ),
                                      ),
                                    ),
                                    if (isNearest) ...[
                                      Gap(6.w),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
                                        decoration: BoxDecoration(
                                          color: appColors.accentGold.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8.r),
                                          border: Border.all(color: appColors.accentGold.withValues(alpha: 0.35), width: 0.7),
                                        ),
                                        child: Text(
                                          'mosque_nearest'.tr(),
                                          style: TextStyle(color: appColors.accentGold, fontWeight: FontWeight.bold, fontSize: 9.5.sp.clamp(9.0, 12.0)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Gap(3.h),
                                Text(
                                  MosqueMetricChip.displayStreet(mosque),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(color: appColors.textMuted, fontSize: 11.sp.clamp(10.0, 13.5)),
                                ),
                                Gap(7.h),
                                Wrap(
                                  spacing: 8.w,
                                  runSpacing: 4.h,
                                  children: [
                                    MosqueMetricChip(icon: Icons.place_outlined, label: MosqueMetricChip.formatDistance(mosque), color: theme.colorScheme.primary, allowEllipsis: true),
                                    MosqueMetricChip(icon: Icons.directions_walk_rounded, label: 'walking_approx'.tr(namedArgs: {'time': '${mosque.walkingMinutes}'}), color: appColors.accentGold, allowEllipsis: true),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Gap(8.w),
                          _DirectionsAction(isNearest: isNearest, onTap: onDirections),
                        ],
                      ),
                    ),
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

class _DirectionsAction extends StatelessWidget {
  final bool isNearest;
  final VoidCallback onTap;
  const _DirectionsAction({required this.isNearest, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    return Semantics(
      button: true,
      label: 'get_directions'.tr(),
      child: Tooltip(
        message: 'get_directions'.tr(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              AppHaptics.medium();
              onTap();
            },
            borderRadius: BorderRadius.circular(13.r),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13.r),
                gradient: isNearest
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
                      )
                    : null,
                color: isNearest ? null : theme.colorScheme.primary.withValues(alpha: 0.10),
                border: Border.all(
                  color: isNearest ? appColors.accentGold.withValues(alpha: 0.5) : theme.colorScheme.primary.withValues(alpha: 0.24),
                  width: 0.85,
                ),
              ),
              child: Icon(
                Icons.navigation_rounded,
                size: 20.sp.clamp(18.0, 23.0),
                color: isNearest ? AppColors.accentLight : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
