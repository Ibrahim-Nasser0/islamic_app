import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/dhikr_item.dart';
import 'dhikr_card_footer.dart';

/// Interactive dhikr card with authentic Arabic sacred script, haptics, and accessible counter.
class DhikrInteractiveCard extends StatelessWidget {
  final DhikrItem item;
  final VoidCallback onTap;

  const DhikrInteractiveCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isDone = item.isCompleted;

    return Semantics(
      button: !isDone,
      label: isDone
          ? 'azkar_done_badge'.tr()
          : '${'azkar_tap_hint'.tr()}: ${item.remainingCount}',
      child: Container(
        decoration: BoxDecoration(
          color: isDone
              ? theme.colorScheme.primary.withValues(alpha: 0.05)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isDone
                ? theme.colorScheme.primary.withValues(alpha: 0.3)
                : appColors.cardBorder,
            width: isDone ? 1.2 : 0.8,
          ),
          boxShadow: appColors.cardShadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDone
                ? null
                : () {
                    AppHaptics.selection();
                    onTap();
                  },
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(18.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  Gap(14.h),
                  Text(
                    item.arabicText,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.dhikrText.copyWith(
                      fontSize: 19.sp,
                      height: 2.1,
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Gap(14.h),
                  DhikrCardFooter(item: item, isDone: isDone),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final appColors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (item.reference != null)
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: appColors.badgeBackground,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                item.reference!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: appColors.accentGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        else
          const SizedBox.shrink(),
        IconButton(
          icon: Icon(Icons.copy_rounded, size: 18.sp, color: appColors.textMuted),
          onPressed: () {
            AppHaptics.light();
            Clipboard.setData(ClipboardData(text: item.arabicText));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('dhikr_copied'.tr()),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          tooltip: 'copy_tooltip'.tr(),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
