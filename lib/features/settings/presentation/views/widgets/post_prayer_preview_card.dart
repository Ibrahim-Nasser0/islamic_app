import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';

/// Authentic Sanctuary notification banner preview inside [PostPrayerCheckinSheet].
class PostPrayerPreviewCard extends StatelessWidget {
  final int delayMinutes;
  final bool isSilent;

  const PostPrayerPreviewCard({
    super.key,
    required this.delayMinutes,
    this.isSilent = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.36),
          width: 0.9,
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22.r,
                      height: 22.r,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6.r),
                        gradient: LinearGradient(
                          colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
                        ),
                      ),
                      child: Icon(
                        FlutterIslamicIcons.solidMosque,
                        size: 12.sp,
                        color: AppColors.accentLight,
                      ),
                    ),
                    Gap(7.w),
                    Expanded(
                      child: Text(
                        'app_name'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5.sp.clamp(9.5, 13.0),
                          fontWeight: FontWeight.w700,
                          color: appColors.textMuted,
                        ),
                      ),
                    ),
                    Icon(
                      isSilent ? Icons.notifications_off_outlined : Icons.volume_up_rounded,
                      size: 13.sp,
                      color: isSilent ? appColors.textMuted : appColors.accentGold,
                    ),
                    Gap(5.w),
                    Text(
                      'post_prayer_preview_now'.tr(),
                      style: TextStyle(
                        fontSize: 10.sp.clamp(9.0, 12.5),
                        color: appColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Gap(7.h),
                Text(
                  'post_prayer_preview_title'.tr(),
                  style: TextStyle(
                    fontSize: 13.sp.clamp(12.0, 16.0),
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Gap(2.h),
                Text(
                  'post_prayer_preview_body'.tr(namedArgs: {'min': '$delayMinutes'}),
                  style: TextStyle(
                    fontSize: 11.sp.clamp(10.0, 13.5),
                    color: appColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.7, color: appColors.cardBorder),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
                    child: Text(
                      'post_prayer_btn_done'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp.clamp(10.5, 14.0),
                        fontWeight: FontWeight.bold,
                        color: appColors.statusSuccess,
                      ),
                    ),
                  ),
                ),
                Container(width: 0.7, color: appColors.cardBorder),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
                    child: Text(
                      'post_prayer_btn_snooze'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp.clamp(10.5, 14.0),
                        fontWeight: FontWeight.w700,
                        color: appColors.accentGold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
