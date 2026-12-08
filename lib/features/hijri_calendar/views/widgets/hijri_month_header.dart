import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/hijri_calendar_month.dart';

/// Header showing Hijri month & year, Gregorian span, navigation arrows, and "Today" button.
class HijriMonthHeader extends StatelessWidget {
  final HijriCalendarMonth month;
  final bool isViewingToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onJumpToToday;

  const HijriMonthHeader({
    super.key,
    required this.month,
    required this.isViewingToday,
    required this.onPrevious,
    required this.onNext,
    required this.onJumpToToday,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final isAr = context.locale.languageCode == 'ar';
    final hijriTitle = isAr
        ? '${month.monthNameAr} ${month.hijriYear} هـ'
        : '${month.monthNameEn} ${month.hijriYear} AH';
    final gregorianSpan =
        isAr ? month.gregorianSpanAr : month.gregorianSpanEn;

    return Row(
      children: [
        _NavChevronButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () {
            AppHaptics.selection();
            onPrevious();
          },
        ),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                hijriTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: appColors.textPrimary,
                ),
              ),
              Gap(2.h),
              Text(
                gregorianSpan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
                  color: appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (!isViewingToday) ...[
          Gap(6.w),
          InkWell(
            onTap: () {
              AppHaptics.light();
              onJumpToToday();
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Text(
                'hijri_today_btn'.tr(),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
        Gap(10.w),
        _NavChevronButton(
          icon: Icons.arrow_forward_ios_rounded,
          onTap: () {
            AppHaptics.selection();
            onNext();
          },
        ),
      ],
    );
  }
}

class _NavChevronButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavChevronButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Material(
      color: appColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: appColors.cardBorder, width: 0.8),
          ),
          child: Icon(icon, size: 20.sp, color: appColors.textPrimary),
        ),
      ),
    );
  }
}
