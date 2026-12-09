import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:quran/quran.dart' as quran;

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Islamic ornamental header banner displayed at the beginning of each Surah
class SurahHeaderBanner extends StatelessWidget {
  final int surahNumber;

  const SurahHeaderBanner({
    super.key,
    required this.surahNumber,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    final isMakki = quran.getPlaceOfRevelation(surahNumber) == 'Makkah';
    final totalVerses = quran.getVerseCount(surahNumber);
    final surahName = quran.getSurahNameArabic(surahNumber);
    final showBasmala = surahNumber != 1 && surahNumber != 9;

    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    appColors.emeraldBevelTop.withValues(alpha: 0.22),
                    appColors.surfaceSubtle,
                  ],
                ),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: appColors.accentGold.withValues(alpha: 0.45),
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RubElHizbMark(size: 14.w, color: appColors.accentGold),
                      Gap(10.w),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'surah_header_title'.tr(namedArgs: {'name': surahName}),
                            textAlign: TextAlign.center,
                            style: AppTypography.quranAyah.copyWith(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: appColors.accentGold,
                            ),
                          ),
                        ),
                      ),
                      Gap(10.w),
                      RubElHizbMark(size: 14.w, color: appColors.accentGold),
                    ],
                  ),
                  Gap(4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isMakki ? 'makki'.tr() : 'madani'.tr(),
                        style: TextStyle(fontSize: 11.sp, color: appColors.textMuted),
                      ),
                      Gap(8.w),
                      Text('•', style: TextStyle(color: appColors.accentGold)),
                      Gap(8.w),
                      Text(
                        'ayahs_count'.tr(namedArgs: {'count': '$totalVerses'}),
                        style: TextStyle(fontSize: 11.sp, color: appColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const ManuscriptCorners(inset: 8, length: 11),
          ],
        ),
        Gap(14.h),

        if (showBasmala) ...[
          Text(
            quran.basmala,
            textAlign: TextAlign.center,
            style: AppTypography.quranAyah.copyWith(
              fontSize: 21.sp,
              color: theme.colorScheme.onSurface,
              height: 1.4,
            ),
          ),
          Gap(12.h),
          const GoldHairlineDivider(jewelSize: 12),
          Gap(14.h),
        ],
      ],
    );
  }
}
