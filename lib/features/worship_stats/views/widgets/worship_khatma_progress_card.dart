import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/animations/button_animation.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/worship_dashboard_summary.dart';

/// Displays Quran Khatma journey progress with Juz badge, animated track, and 3 mini-stat tiles.
class WorshipKhatmaProgressCard extends StatelessWidget {
  final KhatmaProgressSnapshot khatma;

  const WorshipKhatmaProgressCard({super.key, required this.khatma});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAr = context.locale.languageCode == 'ar';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final surahName = isAr ? khatma.currentSurahNameAr : khatma.currentSurahNameEn;
    final pct = (khatma.progress * 100).toStringAsFixed(1);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: appColors.accentGold.withValues(alpha: 0.35), width: 0.9),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OctagonalIconFrame(
                size: 42,
                active: true,
                child: Icon(FlutterIslamicIcons.solidQuran2, size: 19.sp, color: appColors.accentGold),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'worship_khatma_title'.tr(),
                      style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold, color: appColors.textPrimary),
                    ),
                    Gap(2.h),
                    Text(
                      'worship_khatma_juz_badge'.tr(namedArgs: {'juz': '${khatma.currentJuz}'}),
                      style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: appColors.accentGold),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: appColors.accentGold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999.r),
                  border: Border.all(color: appColors.accentGold.withValues(alpha: 0.35), width: 0.75),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: appColors.accentGold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          Gap(14.h),
          LayoutBuilder(
            builder: (_, box) => TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: khatma.progress),
              duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (_, val, _) => Container(
                height: 10.h,
                decoration: BoxDecoration(
                  color: appColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(999.r),
                ),
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: (box.maxWidth * val).clamp(0.0, box.maxWidth),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999.r),
                    gradient: LinearGradient(colors: [theme.colorScheme.primary, appColors.accentGold]),
                  ),
                ),
              ),
            ),
          ),
          Gap(12.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _KhatmaStatCell(
                    label: 'worship_khatma_surah_label'.tr(),
                    value: surahName,
                    accent: appColors.accentGold,
                  ),
                ),
                Gap(8.w),
                Expanded(
                  child: _KhatmaStatCell(
                    label: 'worship_khatma_remaining_label'.tr(),
                    value: 'worship_khatma_ayahs_value'.tr(namedArgs: {'count': '${khatma.remainingAyahs}'}),
                    accent: theme.colorScheme.primary,
                  ),
                ),
                Gap(8.w),
                Expanded(
                  child: _KhatmaStatCell(
                    label: 'worship_khatma_eta_label'.tr(),
                    value: 'worship_khatma_days_value'.tr(namedArgs: {'days': '${khatma.estimatedDaysRemaining}'}),
                    accent: appColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Gap(14.h),
          CustomButton(
            text: 'worship_continue_quran_btn'.tr(),
            icon: Icons.menu_book_rounded,
            height: 46.h,
            borderRadius: 14,
            onPressed: () {
              AppHaptics.medium();
              AppRouter.navigateTo(
                context,
                Routes.quranReader,
                arguments: {
                  'surahNumber': khatma.currentSurahNumber,
                  'initialAyah': khatma.currentAyahInSurah,
                },
              );
            },
          ).buttonAnimation(),
        ],
      ),
    );
  }
}

class _KhatmaStatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _KhatmaStatCell({required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: appColors.cardBorder, width: 0.75),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: 9.5.sp, color: appColors.textMuted)),
          Gap(3.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: accent, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
