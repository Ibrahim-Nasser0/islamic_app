import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';

/// App Bar for Quran Reader with localized tooltips, reading mode switch, and accessible font scaling.
class QuranReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final double fontSize;
  final bool isContinuousMode;
  final VoidCallback onToggleMode;
  final VoidCallback onIncreaseFont;
  final VoidCallback onDecreaseFont;

  const QuranReaderAppBar({
    super.key,
    required this.title,
    required this.fontSize,
    required this.isContinuousMode,
    required this.onToggleMode,
    required this.onIncreaseFont,
    required this.onDecreaseFont,
  });

  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title,
        style: AppTypography.h4.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ),
      actions: [
        IconButton(
          tooltip: isContinuousMode
              ? 'quran_mode_verses_tooltip'.tr()
              : 'quran_mode_mushaf_tooltip'.tr(),
          icon: Icon(
            isContinuousMode
                ? Icons.view_headline_rounded
                : Icons.auto_stories_rounded,
            size: 21.sp,
            color: appColors.accentGold,
          ),
          onPressed: () {
            AppHaptics.light();
            onToggleMode();
          },
        ),
        Container(
          margin: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: appColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: appColors.cardBorder, width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FontButton(
                label: 'A-',
                semanticsLabel: 'decrease_font_tooltip'.tr(),
                color: appColors.textMuted,
                fontSize: 11.sp,
                onTap: onDecreaseFont,
              ),
              Gap(2.w),
              _FontButton(
                label: 'A+',
                semanticsLabel: 'increase_font_tooltip'.tr(),
                color: appColors.accentGold,
                fontSize: 12.sp,
                onTap: onIncreaseFont,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FontButton extends StatelessWidget {
  final String label;
  final String semanticsLabel;
  final Color color;
  final double fontSize;
  final VoidCallback onTap;

  const _FontButton({
    required this.label,
    required this.semanticsLabel,
    required this.color,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Tooltip(
        message: semanticsLabel,
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          borderRadius: BorderRadius.circular(6.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
