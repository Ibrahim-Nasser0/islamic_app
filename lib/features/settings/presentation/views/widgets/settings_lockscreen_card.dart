import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/widgets/custom_bottom_sheet.dart';

import 'lockscreen_tools_sheet.dart';
import 'settings_configurable_switcher_row.dart';

/// Compact Lockscreen & Alarm Reliability card opening [LockscreenToolsSheet] on tap.
class SettingsLockscreenCard extends StatelessWidget {
  final bool adhanLockscreen;
  final bool isReliabilityOptimal;
  final ValueChanged<bool> onLockscreenChanged;
  final VoidCallback onPreviewAdhan;
  final VoidCallback onPreviewAzkar;
  final VoidCallback onFixPermissions;

  const SettingsLockscreenCard({
    super.key,
    required this.adhanLockscreen,
    required this.isReliabilityOptimal,
    required this.onLockscreenChanged,
    required this.onPreviewAdhan,
    required this.onPreviewAzkar,
    required this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isReliabilityOptimal
              ? appColors.cardBorder
              : theme.colorScheme.error.withValues(alpha: 0.4),
          width: 0.85,
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: SettingsConfigurableSwitcherRow(
        title: 'adhan_lockscreen_title'.tr(),
        subtitle: isReliabilityOptimal
            ? 'lockscreen_status_optimal'.tr()
            : 'lockscreen_status_warning'.tr(),
        offSubtitle: 'adhan_lockscreen_desc'.tr(),
        icon: Icons.screen_lock_portrait_rounded,
        value: adhanLockscreen,
        canOpenWhenOff: true,
        isWarning: !isReliabilityOptimal,
        activeSwitchIcon: Icons.visibility_rounded,
        inactiveSwitchIcon: Icons.visibility_off_rounded,
        onChanged: onLockscreenChanged,
        onConfigure: () => showCustomBottomSheet(
          context: context,
          child: LockscreenToolsSheet(
            isReliabilityOptimal: isReliabilityOptimal,
            onPreviewAdhan: onPreviewAdhan,
            onPreviewAzkar: onPreviewAzkar,
            onFixPermissions: onFixPermissions,
          ),
        ),
      ),
    );
  }
}
