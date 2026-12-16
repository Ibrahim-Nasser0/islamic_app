import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_icon_badge.dart';

/// Shared interactive list action row inside [SettingsAboutCard].
class SettingsAboutActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const SettingsAboutActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 2.w),
          child: Row(
            children: [
              SettingsIconBadge(icon: icon),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11.5.sp, color: appColors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(trailingIcon, size: 15.sp, color: appColors.accentGold),
            ],
          ),
        ),
      ),
    );
  }
}
