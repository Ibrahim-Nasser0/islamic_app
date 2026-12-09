import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_switcher_button.dart';
import 'settings_customize_bar.dart';
import 'settings_icon_badge.dart';

/// Unified Settings row pairing a direct 1-tap toggle with an aligned Customize bar.
class SettingsConfigurableSwitcherRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? offSubtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onConfigure;
  final bool canOpenWhenOff;
  final bool isWarning;
  final IconData? activeSwitchIcon;
  final IconData? inactiveSwitchIcon;

  const SettingsConfigurableSwitcherRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.offSubtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
    required this.onConfigure,
    this.canOpenWhenOff = false,
    this.isWarning = false,
    this.activeSwitchIcon = Icons.check_rounded,
    this.inactiveSwitchIcon = Icons.close_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final showConfigure = value || canOpenWhenOff;
    final cueColor = isWarning ? theme.colorScheme.error : appColors.accentGold;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final idleSub = !value ? (offSubtitle ?? (!showConfigure ? subtitle : null)) : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              AppHaptics.light();
              showConfigure ? onConfigure() : onChanged(true);
            },
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16.w,
                11.h,
                16.w,
                showConfigure ? 8.h : 11.h,
              ),
              child: Row(
                children: [
                  SettingsIconBadge(icon: icon),
                  Gap(14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                        if (idleSub != null) ...[
                          Gap(2.h),
                          Text(
                            idleSub,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Gap(8.w),
                  CustomSwitcherButton(
                    value: value,
                    activeIcon: activeSwitchIcon,
                    inactiveIcon: inactiveSwitchIcon,
                    onChanged: onChanged,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: showConfigure
              ? SettingsCustomizeBar(
                  summary: subtitle,
                  cueColor: cueColor,
                  isWarning: isWarning,
                  onTap: onConfigure,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
