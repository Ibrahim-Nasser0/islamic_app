import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/responsive/responsive_content_frame.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Structured shimmer loading skeleton mirroring [WorshipDashboardScreen] card layout.
class WorshipDashboardSkeleton extends StatelessWidget {
  const WorshipDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomSkeleton(height: 46.h, borderRadius: 16),
            Gap(14.h),
            CustomSkeleton(height: 185.h, borderRadius: 20),
            Gap(14.h),
            CustomSkeleton(height: 260.h, borderRadius: 20),
            Gap(14.h),
            CustomSkeleton(height: 170.h, borderRadius: 20),
          ],
        ),
      ),
    );
  }
}

/// Recovery card displayed when [WorshipStatsCubit] fails before initial data is loaded.
class WorshipDashboardErrorView extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const WorshipDashboardErrorView({
    super.key,
    this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: appColors.cardBorder, width: 0.9),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bar_chart_rounded,
                size: 36.sp,
                color: appColors.accentGold,
              ),
              Gap(10.h),
              Text(
                'worship_load_error_title'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: appColors.textPrimary,
                ),
              ),
              if (message != null && message!.trim().isNotEmpty) ...[
                Gap(6.h),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp, color: appColors.textSecondary),
                ),
              ],
              Gap(16.h),
              CustomButton(
                text: 'retry'.tr(),
                height: 44.h,
                borderRadius: 14,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
