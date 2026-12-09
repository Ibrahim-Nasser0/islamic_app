import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '/../../../../core/utils/extensions.dart';
import '/../../../../core/utils/haptics.dart';

/// Structured 2x2 Sanctuary overview metrics grid for [SettingsHeroHeader].
class SettingsHeroMetricsGrid extends StatelessWidget {
  final String locationName;
  final bool athanEnabled;
  final String athanValue;
  final String alertsValue;
  final bool isReliabilityOptimal;
  final VoidCallback? onFixPermissions;

  const SettingsHeroMetricsGrid({
    super.key,
    required this.locationName,
    required this.athanEnabled,
    required this.athanValue,
    required this.alertsValue,
    required this.isReliabilityOptimal,
    this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SettingsHeroMetricTile(
                  icon: Icons.location_on_rounded,
                  label: 'hero_location_label'.tr(),
                  value: locationName,
                ),
              ),
              Gap(8.w),
              Expanded(
                child: SettingsHeroMetricTile(
                  icon: athanEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  label: 'hero_athan_label'.tr(),
                  value: athanValue,
                  accentColor: athanEnabled ? appColors.accentGold : appColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Gap(8.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SettingsHeroMetricTile(
                  icon: Icons.notifications_active_rounded,
                  label: 'hero_alerts_label'.tr(),
                  value: alertsValue,
                  accentColor: theme.colorScheme.primary,
                ),
              ),
              Gap(8.w),
              Expanded(
                child: SettingsHeroMetricTile(
                  icon: isReliabilityOptimal ? Icons.verified_user_rounded : Icons.shield_outlined,
                  label: 'hero_readiness_label'.tr(),
                  value: isReliabilityOptimal
                      ? 'hero_ready_status'.tr()
                      : 'hero_attention_status'.tr(),
                  accentColor: isReliabilityOptimal
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                  onTap: !isReliabilityOptimal && onFixPermissions != null
                      ? () {
                          AppHaptics.light();
                          onFixPermissions!();
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact overview metric cell used inside [SettingsHeroMetricsGrid].
class SettingsHeroMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;
  final VoidCallback? onTap;

  const SettingsHeroMetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final tint = accentColor ?? appColors.accentGold;
    final content = Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tint.withValues(alpha: 0.22), width: 0.75),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Icon(icon, size: 15.sp, color: tint),
          ),
          Gap(7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: appColors.textMuted),
                ),
                Gap(2.h),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12.r), child: content),
    );
  }
}
