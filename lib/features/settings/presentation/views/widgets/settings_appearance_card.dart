import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/theme/theme_cubit.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/widgets/custom_filter_dropdown.dart';
import 'package:islamic_app/core/widgets/custom_switcher_tile.dart';

import '../../cubit/settings_cubit.dart';
import 'settings_icon_badge.dart';

/// Unified Settings card pairing 1-tap Theme switcher and 1-tap Language picker.
class SettingsAppearanceCard extends StatelessWidget {
  const SettingsAppearanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: appColors.cardBorder, width: 0.8),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            buildWhen: (p, c) => p != c,
            builder: (context, themeMode) {
              final isNightTheme = themeMode == ThemeMode.dark;
              return CustomSwitcherTile(
                title: isNightTheme ? 'dark_mode'.tr() : 'light_mode'.tr(),
                subtitle:
                    isNightTheme ? 'theme_dark_desc'.tr() : 'theme_light_desc'.tr(),
                icon: isNightTheme ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                iconColor: appColors.accentGold,
                value: isNightTheme,
                activeSwitchIcon: Icons.nightlight_round,
                inactiveSwitchIcon: Icons.wb_sunny_rounded,
                onChanged: (val) => context
                    .read<ThemeCubit>()
                    .setThemeMode(val ? ThemeMode.dark : ThemeMode.light),
              );
            },
          ),
          Divider(color: appColors.cardBorder, height: 1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                const SettingsIconBadge(icon: Icons.language_rounded),
                Gap(14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'app_language'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Gap(2.h),
                      Text(
                        'app_language_desc'.tr(),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: appColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomFilterDropdown<String>(
                  selectedValue: context.locale.languageCode,
                  items: const [
                    CustomFilterDropdownItem(value: 'ar', label: 'العربية'),
                    CustomFilterDropdownItem(value: 'en', label: 'English'),
                  ],
                  onSelected: (code) {
                    try {
                      context.read<SettingsCubit>().setLanguageCode(code);
                    } catch (e) {
                      debugPrint('Failed to set language in SettingsCubit: $e');
                    }
                    context.setLocale(Locale(code));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
