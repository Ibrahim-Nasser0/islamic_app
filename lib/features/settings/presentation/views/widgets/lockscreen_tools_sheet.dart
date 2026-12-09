import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_button.dart';
import 'settings_icon_badge.dart';

/// Modal sheet exposing lockscreen alert previews and native permission diagnostics.
class LockscreenToolsSheet extends StatelessWidget {
  final bool isReliabilityOptimal;
  final VoidCallback onPreviewAdhan;
  final VoidCallback onPreviewAzkar;
  final VoidCallback onFixPermissions;

  const LockscreenToolsSheet({
    super.key,
    required this.isReliabilityOptimal,
    required this.onPreviewAdhan,
    required this.onPreviewAzkar,
    required this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SettingsIconBadge(icon: Icons.screen_lock_portrait_rounded),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('lockscreen_sheet_title'.tr(), style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                      Gap(2.h),
                      Text('lockscreen_sheet_sub'.tr(), style: TextStyle(fontSize: 11.5.sp, color: appColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            Gap(14.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: (isReliabilityOptimal ? theme.colorScheme.primary : theme.colorScheme.error).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: (isReliabilityOptimal ? theme.colorScheme.primary : theme.colorScheme.error).withValues(alpha: 0.32),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isReliabilityOptimal ? Icons.verified_user_rounded : Icons.shield_outlined,
                    size: 20.sp,
                    color: isReliabilityOptimal ? theme.colorScheme.primary : theme.colorScheme.error,
                  ),
                  Gap(10.w),
                  Expanded(
                    child: Text(
                      isReliabilityOptimal ? 'lockscreen_status_optimal'.tr() : 'alarm_reliability_banner'.tr(),
                      style: TextStyle(fontSize: 12.sp, color: theme.colorScheme.onSurface),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      AppHaptics.light();
                      Navigator.pop(context);
                      onFixPermissions();
                    },
                    child: Text('fix_permissions'.tr(), style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: appColors.accentGold)),
                  ),
                ],
              ),
            ),
            Gap(12.h),
            Row(
              children: [
                Expanded(
                  child: _PreviewButton(
                    icon: Icons.mosque_rounded,
                    label: 'preview_native_adhan'.tr(),
                    onTap: () { Navigator.pop(context); onPreviewAdhan(); },
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: _PreviewButton(
                    icon: Icons.auto_awesome_rounded,
                    label: 'preview_native_azkar'.tr(),
                    onTap: () { Navigator.pop(context); onPreviewAzkar(); },
                  ),
                ),
              ],
            ),
            Gap(16.h),
            CustomButton(
              text: 'ok'.tr(),
              height: 46.h,
              borderRadius: 14,
              onPressed: () { AppHaptics.light(); Navigator.pop(context); },
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PreviewButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () { AppHaptics.light(); onTap(); },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 48.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: appColors.accentGold.withValues(alpha: 0.35), width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17.sp, color: appColors.accentGold),
              Gap(6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
