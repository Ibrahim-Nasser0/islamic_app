import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/dua_item.dart';
import 'dua_counter_pill.dart';

/// Sanctuary Dua card preserving authentic Arabic script across locales.
class DuaCard extends StatelessWidget {
  final DuaItem item;
  final bool isFavorite;
  final int remainingCount;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTapCounter;

  const DuaCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.remainingCount,
    required this.onToggleFavorite,
    required this.onTapCounter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isFavorite
              ? appColors.accentGold.withValues(alpha: 0.45)
              : appColors.cardBorder,
          width: isFavorite ? 1.0 : 0.85,
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTopRow(context, appColors, lang),
          Gap(6.h),
          Text(
            item.titleFor(lang),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: appColors.textPrimary,
            ),
          ),
          Gap(10.h),
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: appColors.quranPageBackground,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: appColors.cardBorder.withValues(alpha: 0.7),
                width: 0.7,
              ),
            ),
            child: SelectableText(
              item.arabicText,
              textDirection: ui.TextDirection.rtl,
              textAlign: TextAlign.right,
              style: AppTypography.quranAyah.copyWith(
                fontSize: 19.sp,
                color: appColors.quranAyahText,
                height: 1.85,
              ),
            ),
          ),
          Gap(12.h),
          _buildFooterRow(theme, appColors, lang),
        ],
      ),
    );
  }

  Widget _buildTopRow(
    BuildContext context,
    AppThemeColors appColors,
    String lang,
  ) =>
      Row(
        children: [
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: appColors.badgeBackground,
                borderRadius: BorderRadius.circular(999.r),
              ),
              child: Text(
                item.referenceFor(lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: appColors.accentGold,
                ),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'duas_favorite_tooltip'.tr(),
            visualDensity: VisualDensity.compact,
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 20.sp,
              color: isFavorite ? appColors.accentGold : appColors.textMuted,
            ),
            onPressed: () {
              AppHaptics.medium();
              onToggleFavorite();
            },
          ),
          IconButton(
            tooltip: 'copy_tooltip'.tr(),
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.copy_rounded, size: 18.sp, color: appColors.textMuted),
            onPressed: () => _copyDua(context),
          ),
        ],
      );

  Widget _buildFooterRow(
    ThemeData theme,
    AppThemeColors appColors,
    String lang,
  ) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              item.fadlFor(lang),
              style: TextStyle(
                fontSize: 12.sp,
                color: appColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          Gap(10.w),
          DuaCounterPill(
            remainingCount: remainingCount,
            recommendedCount: item.recommendedCount,
            onTap: onTapCounter,
          ),
        ],
      );

  void _copyDua(BuildContext context) {
    AppHaptics.light();
    Clipboard.setData(ClipboardData(text: item.arabicText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('dua_copied'.tr()),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
