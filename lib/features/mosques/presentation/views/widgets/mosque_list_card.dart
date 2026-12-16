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
import 'mosque_directions_button.dart';
import 'mosque_metric_chip.dart';

/// Sanctuary Mosque List Card with Nearest spotlight, octagonal crest, & clear directions button.
class MosqueListCard extends StatelessWidget {
  final Mosque mosque;
  final bool isNearest;
  final EdgeInsetsGeometry? margin;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  const MosqueListCard({
    super.key,
    required this.mosque,
    this.isNearest = false,
    this.margin,
    required this.onTap,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Padding(
      padding:
          margin ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.5.h),
      child: TactilePressScale(
        builder: (context, onHighlight) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isNearest
                  ? appColors.accentGold.withValues(alpha: 0.55)
                  : appColors.cardBorder,
              width: isNearest ? 1.05 : 0.85,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isNearest)
                  Container(height: 2.5.h, color: appColors.accentGold),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onHighlightChanged: onHighlight,
                    onTap: () {
                      AppHaptics.light();
                      onTap();
                    },
                    child: Padding(
                      padding: EdgeInsets.all(13.r.clamp(10.0, 15.0)),
                      child: Row(
                        children: [
                          OctagonalIconFrame(
                            size: 40,
                            active: isNearest,
                            child: Icon(
                              FlutterIslamicIcons.locationMosque,
                              size: 18.sp.clamp(16.0, 21.0),
                              color: isNearest
                                  ? AppColors.accentLight
                                  : appColors.accentGold,
                            ),
                          ),
                          Gap(12.w.clamp(8.0, 14.0)),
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
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp.clamp(13.0, 17.0),
                                            ),
                                      ),
                                    ),
                                    if (isNearest) ...[
                                      Gap(6.w.clamp(4.0, 8.0)),
                                      Flexible(
                                        flex: 0,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 7.w.clamp(5.0, 9.0),
                                            vertical: 2.5.h.clamp(2.0, 4.0),
                                          ),
                                          decoration: BoxDecoration(
                                            color: appColors.accentGold
                                                .withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(
                                              8.r.clamp(6.0, 10.0),
                                            ),
                                            border: Border.all(
                                              color: appColors.accentGold
                                                  .withValues(alpha: 0.35),
                                              width: 0.7,
                                            ),
                                          ),
                                          child: Text(
                                            'mosque_nearest'.tr(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: appColors.accentGold,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 9.5.sp.clamp(9.0, 12.0),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Gap(3.h.clamp(2.0, 5.0)),
                                Text(
                                  MosqueMetricChip.displayStreet(mosque),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: appColors.textMuted,
                                    fontSize: 11.sp.clamp(10.0, 13.5),
                                  ),
                                ),
                                Gap(7.h.clamp(5.0, 9.0)),
                                Wrap(
                                  spacing: 8.w.clamp(6.0, 10.0),
                                  runSpacing: 4.h.clamp(3.0, 6.0),
                                  children: [
                                    MosqueMetricChip(
                                      icon: Icons.place_outlined,
                                      label: MosqueMetricChip.formatDistance(
                                        mosque,
                                      ),
                                      color: theme.colorScheme.primary,
                                      allowEllipsis: true,
                                    ),
                                    MosqueMetricChip(
                                      icon: Icons.directions_walk_rounded,
                                      label: 'walking_approx'.tr(
                                        namedArgs: {
                                          'time': '${mosque.walkingMinutes}',
                                        },
                                      ),
                                      color: appColors.accentGold,
                                      allowEllipsis: true,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Gap(8.w.clamp(6.0, 10.0)),
                          MosqueDirectionsButton(
                            isNearest: isNearest,
                            onTap: onDirections,
                          ),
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
