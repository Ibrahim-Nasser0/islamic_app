import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animations/button_animation.dart';
import '../../../../core/widgets/custom_button.dart';

/// Previous / Next Surah action controls rendered at the bottom of [QuranReaderScreen].
class SurahNavigationRow extends StatelessWidget {
  final int surahNumber;
  final ValueChanged<int> onChangeSurah;

  const SurahNavigationRow({
    super.key,
    required this.surahNumber,
    required this.onChangeSurah,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);

    return Row(
      children: [
        if (surahNumber > 1)
          Expanded(
            child: CustomButton(
              text: 'previous_surah'.tr(),
              icon: Icons.arrow_back_rounded,
              isOutlined: true,
              color: appColors.cardBorder,
              textColor: theme.colorScheme.onSurface,
              height: 46.h,
              borderRadius: 12,
              onPressed: () => onChangeSurah(surahNumber - 1),
            ).buttonAnimation(),
          )
        else
          const Spacer(),
        if (surahNumber > 1 && surahNumber < 114) Gap(12.w),
        if (surahNumber < 114)
          Expanded(
            child: CustomButton(
              text: 'next_surah'.tr(),
              icon: Icons.arrow_forward_rounded,
              iconAfterText: true,
              color: appColors.accentGold,
              textColor: theme.colorScheme.onPrimary,
              height: 46.h,
              borderRadius: 12,
              onPressed: () => onChangeSurah(surahNumber + 1),
            ).buttonAnimation(),
          )
        else
          const Spacer(),
      ],
    );
  }
}
