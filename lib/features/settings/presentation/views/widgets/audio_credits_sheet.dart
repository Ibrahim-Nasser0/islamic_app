import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions.dart';

/// Bottom sheet displaying formal source attribution for all bundled audio clips.
class AudioCreditsSheet extends StatelessWidget {
  const AudioCreditsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final items = [
      ('credits_adhan_title'.tr(), 'islamweb.net'),
      (
        'credits_takbeer_title'.tr(),
        'Sheikh Ali Mullah (Haramain Recordings via archive.org)',
      ),
      (
        'credits_salawat_title'.tr(),
        'Ahmed_AbdElnaser via ZEDGE (notification-sounds/b26c)',
      ),
      (
        'credits_pre_adhan_zedge_title'.tr(),
        '3mrmokhtar via ZEDGE (notification-sounds/e187)',
      ),
      (
        'credits_pre_adhan_voice_title'.tr(),
        'Edge Arabic Neural Voice + Harmonic Chime Synthesis',
      ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 22.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.library_music_rounded,
                  color: appColors.accentGold,
                  size: 20.sp,
                ),
                Gap(10.w),
                Expanded(
                  child: Text(
                    'audio_credits_title'.tr(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Gap(4.h),
            Text(
              'audio_credits_subtitle'.tr(),
              style: TextStyle(fontSize: 12.sp, color: appColors.textSecondary),
            ),
            Gap(14.h),
            ...items.map(
              (item) => Container(
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: appColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: appColors.cardBorder, width: 0.75),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$1,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: appColors.textPrimary,
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: appColors.accentGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
