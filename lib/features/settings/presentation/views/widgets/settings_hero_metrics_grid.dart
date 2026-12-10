import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '/../../../../core/utils/extensions.dart';
import '/../../../../core/utils/haptics.dart';
import 'settings_hero_metric_tile.dart';

/// Structured 2x2 frosted glass overview grid rendered inside [SettingsHeroHeader].
class SettingsHeroMetricsGrid extends StatelessWidget {
  final String locationName;
  final bool athanEnabled;
  final String athanValue;
  final String alertsValue;
  final bool isReliabilityOptimal;
  final VoidCallback? onLocationTap;
  final VoidCallback? onMuadhinTap;
  final VoidCallback? onFixPermissions;

  const SettingsHeroMetricsGrid({
    super.key,
    required this.locationName,
    required this.athanEnabled,
    required this.athanValue,
    required this.alertsValue,
    required this.isReliabilityOptimal,
    this.onLocationTap,
    this.onMuadhinTap,
    this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final gold = appColors.accentGold;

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
                  accentColor: gold,
                  onTap: onLocationTap,
                ),
              ),
              Gap(8.w),
              Expanded(
                child: SettingsHeroMetricTile(
                  icon: athanEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  label: 'hero_athan_label'.tr(),
                  value: athanValue,
                  accentColor: athanEnabled ? gold : Colors.white.withValues(alpha: 0.7),
                  onTap: onMuadhinTap,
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
                  accentColor: gold,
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
                      ? appColors.statusSuccess
                      : appColors.statusWarning,
                  isWarning: !isReliabilityOptimal,
                  onTap: !isReliabilityOptimal && onFixPermissions != null
                      ? onFixPermissions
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

/// Interactive warning strip shown inside [SettingsHeroHeader] when permissions need setup.
class SettingsHeroReliabilityBanner extends StatelessWidget {
  final VoidCallback onTap;

  const SettingsHeroReliabilityBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final warn = context.appColors.statusWarning;
    return Material(
      color: warn.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: warn.withValues(alpha: 0.45), width: 0.8),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 15.sp, color: Colors.white),
              Gap(8.w),
              Expanded(
                child: Text(
                  'lockscreen_status_warning'.tr(),
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
