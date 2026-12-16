import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';

/// Shared entry card linking to the Prophetic & Quranic Duas Library.
class AzkarDuasEntryCard extends StatelessWidget {
  const AzkarDuasEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          AppRouter.navigateTo(context, Routes.duas);
        },
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: appColors.accentGold.withValues(alpha: 0.40),
              width: 0.9,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: Row(
            children: [
              OctagonalIconFrame(
                size: 46,
                active: true,
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 21.sp,
                  color: appColors.accentGold,
                ),
              ),
              Gap(14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'duas_library_title'.tr(),
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: appColors.textPrimary,
                      ),
                    ),
                    Gap(3.h),
                    Text(
                      'duas_library_subtitle'.tr(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16.sp,
                color: appColors.accentGold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
