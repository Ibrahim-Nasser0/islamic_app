import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../../../core/widgets/custom_switcher_tile.dart';
import '../../../../../core/widgets/islamic/desktop_beta_badge.dart';
import '../../../domain/entities/windows_desktop_prefs.dart';
import 'settings_desktop_island_options.dart';

/// Windows-only desktop settings card (Top Bar vs Side Rail, Dynamic Island, Tray, Audio).
class SettingsDesktopCard extends StatelessWidget {
  const SettingsDesktopCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAr = context.locale.languageCode == 'ar';

    return BlocBuilder<WindowsDesktopCubit, WindowsDesktopPrefs>(
      buildWhen: (p, c) => p != c,
      builder: (context, prefs) {
        final cubit = context.read<WindowsDesktopCubit>();
        return Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: appColors.cardBorder, width: 0.9),
            boxShadow: appColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.desktop_windows_rounded,
                      size: 18.sp, color: appColors.accentGold),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      'win_desktop_card_title'.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: appColors.textPrimary,
                      ),
                    ),
                  ),
                  Gap(6.w.clamp(4.0, 8.0)),
                  const DesktopBetaBadge(showVersion: true, compact: true),
                ],
              ),
              Gap(12.h),
              _label('win_nav_style_label'.tr(), appColors),
              Gap(6.h),
              CustomSegmentedControl(
                options: [
                  'win_nav_auto'.tr(),
                  'win_nav_top_bar'.tr(),
                  'win_nav_side_rail'.tr(),
                ],
                selectedIndex: prefs.navStyle.index,
                onValueChanged: (i) =>
                    cubit.setNavStyle(WindowsNavStyle.values[i]),
              ),
              Gap(12.h),
              _label('win_island_mode_label'.tr(), appColors),
              Gap(6.h),
              CustomSegmentedControl(
                options: [
                  'win_island_open'.tr(),
                  'win_island_compact'.tr(),
                  'win_island_alerts_only'.tr(),
                  'win_island_off'.tr(),
                ],
                selectedIndex: prefs.islandMode.index,
                onValueChanged: (i) =>
                    cubit.setIslandMode(WindowsIslandMode.values[i]),
              ),
              if (prefs.islandMode != WindowsIslandMode.off) ...[
                Gap(12.h),
                _label('win_island_position_label'.tr(), appColors),
                Gap(6.h),
                CustomSegmentedControl(
                  options: [
                    'win_island_pos_center'.tr(),
                    'win_island_pos_right'.tr(),
                    'win_island_pos_left'.tr(),
                  ],
                  selectedIndex: prefs.islandPosition.index,
                  onValueChanged: (i) => cubit.setIslandPosition(
                    WindowsIslandPosition.values[i],
                  ),
                ),
                Gap(8.h),
                CustomSwitcherTile(
                  icon: Icons.fullscreen_rounded,
                  title: 'win_hide_fullscreen_title'.tr(),
                  subtitle: 'win_hide_fullscreen_sub'.tr(),
                  value: prefs.hideIslandInFullscreen,
                  onChanged: cubit.setHideInFullscreen,
                ),
                Gap(4.h),
                SettingsDesktopIslandOptions(prefs: prefs, cubit: cubit),
              ],
              Gap(4.h),
              CustomSwitcherTile(
                icon: Icons.power_settings_new_rounded,
                title: 'win_launch_startup_title'.tr(),
                subtitle: 'win_launch_startup_sub'.tr(),
                value: prefs.launchAtStartup,
                onChanged: cubit.setLaunchAtStartup,
              ),
              Gap(4.h),
              CustomSwitcherTile(
                icon: Icons.minimize_rounded,
                title: 'win_min_tray_title'.tr(),
                subtitle: 'win_min_tray_sub'.tr(),
                value: prefs.minimizeToTrayOnClose,
                onChanged: cubit.setMinimizeToTray,
              ),
              Gap(10.h),
              Row(
                children: [
                  Icon(Icons.volume_up_rounded,
                      size: 16.sp, color: appColors.accentGold),
                  Gap(6.w),
                  Expanded(
                    child: Text(
                      'win_adhan_volume_label'.tr(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: appColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${(prefs.adhanVolume * 100).round()}%',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: prefs.adhanVolume,
                min: 0.1,
                max: 1.0,
                divisions: 9,
                onChanged: (v) {
                  AppHaptics.selection();
                  cubit.setAdhanVolume(v);
                },
              ),
              Gap(6.h),
              CustomButton(
                text: 'win_preview_island_btn'.tr(),
                icon: Icons.auto_awesome_rounded,
                onPressed: () {
                  AppHaptics.medium();
                  cubit.previewIsland(isAr: isAr);
                },
              ).buttonAnimation(),
            ],
          ),
        );
      },
    );
  }

  Widget _label(String text, AppThemeColors appColors) => Text(
        text,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: appColors.textMuted,
        ),
      );
}
