import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/widgets.dart';

/// Shared error state view with retry CTA for Nearby Mosques.
class MosquesErrorView extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;

  const MosquesErrorView({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OctagonalIconFrame(
              size: 62,
              child: Icon(
                Icons.wifi_off_rounded,
                size: 26.sp.clamp(22.0, 30.0),
                color: theme.colorScheme.error,
              ),
            ),
            Gap(14.h),
            Text(
              errorMessage ?? 'no_mosques_found'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: appColors.textMuted,
                fontSize: 13.sp.clamp(12.0, 16.0),
              ),
            ),
            Gap(18.h),
            CustomButton(
              text: 'retry'.tr(),
              width: 150.w.clamp(130.0, 190.0),
              height: 44.h.clamp(40.0, 50.0),
              borderRadius: 12,
              fontSize: 13.sp.clamp(12.0, 15.0),
              onPressed: onRetry,
            ).buttonAnimation(),
          ],
        ),
      ),
    );
  }
}

/// Empty state view displayed when no mosques match current radius or search query.
class MosquesEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;

  const MosquesEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OctagonalIconFrame(
              size: 62,
              active: true,
              child: Icon(
                FlutterIslamicIcons.locationMosque,
                size: 26.sp.clamp(22.0, 30.0),
                color: appColors.accentGold,
              ),
            ),
            Gap(16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 15.5.sp.clamp(14.0, 19.0),
              ),
            ),
            Gap(6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: appColors.textMuted,
                fontSize: 12.5.sp.clamp(11.5, 15.0),
              ),
            ),
            if (actionText != null && onAction != null) ...[
              Gap(18.h),
              CustomButton(
                text: actionText!,
                width: 150.w.clamp(130.0, 190.0),
                height: 44.h.clamp(40.0, 50.0),
                borderRadius: 12,
                fontSize: 13.sp.clamp(12.0, 15.0),
                onPressed: onAction,
              ).buttonAnimation(),
            ],
          ],
        ),
      ),
    );
  }
}
