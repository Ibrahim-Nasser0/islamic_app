import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/worship_dashboard_summary.dart';

/// Displays Quran Khatma completion progress calculated from Daily Wird cursor & state.
class WorshipKhatmaProgressCard extends StatelessWidget {
  final KhatmaProgressSnapshot khatma;

  const WorshipKhatmaProgressCard({super.key, required this.khatma});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAr = context.locale.languageCode == 'ar';
    final surahName =
        isAr ? khatma.currentSurahNameAr : khatma.currentSurahNameEn;
    final pct = (khatma.progress * 100).toStringAsFixed(1);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.35),
          width: 0.9,
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 20.sp,
                color: appColors.accentGold,
              ),
              Gap(8.w),
              Expanded(
                child: Text(
                  'worship_khatma_title'.tr(),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: appColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: appColors.badgeBackground,
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w800,
                    color: appColors.accentGold,
                  ),
                ),
              ),
            ],
          ),
          Gap(12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(999.r),
            child: LinearProgressIndicator(
              value: khatma.progress,
              minHeight: 10.h,
              backgroundColor: appColors.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
          ),
          Gap(10.h),
          Text(
            'worship_khatma_position'.tr(namedArgs: {
              'surah': surahName,
              'juz': '${khatma.currentJuz}',
              'completed': '${khatma.completedAyahs}',
              'total': '${khatma.totalAyahs}',
            }),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: appColors.textPrimary,
            ),
          ),
          Gap(4.h),
          Text(
            'worship_khatma_eta'.tr(namedArgs: {
              'remaining': '${khatma.remainingAyahs}',
              'daily': '${khatma.dailyTargetAyahs}',
              'days': '${khatma.estimatedDaysRemaining}',
            }),
            style: TextStyle(
              fontSize: 11.5.sp,
              color: appColors.textSecondary,
            ),
          ),
          Gap(14.h),
          CustomButton(
            text: 'worship_continue_quran_btn'.tr(),
            height: 44.h,
            borderRadius: 14,
            onPressed: () {
              AppHaptics.medium();
              AppRouter.navigateTo(
                context,
                Routes.quranReader,
                arguments: {
                  'surahNumber': khatma.currentSurahNumber,
                  'initialAyah': 1,
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
