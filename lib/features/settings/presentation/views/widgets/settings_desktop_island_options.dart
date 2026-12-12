import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../../../core/widgets/custom_switcher_tile.dart';
import '../../../domain/entities/windows_desktop_prefs.dart';

/// Sub-panel inside [SettingsDesktopCard] configuring Island Azkar, mini orb, & Hadith/Wird cadence.
class SettingsDesktopIslandOptions extends StatelessWidget {
  final WindowsDesktopPrefs prefs;
  final WindowsDesktopCubit cubit;

  const SettingsDesktopIslandOptions({
    super.key,
    required this.prefs,
    required this.cubit,
  });

  static const _intervals = [15, 30, 60, 120];

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final selectedIdx = _intervals.indexOf(prefs.islandSpotlightIntervalMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSwitcherTile(
          icon: Icons.auto_awesome_mosaic_rounded,
          title: 'win_island_azkar_title'.tr(),
          subtitle: 'win_island_azkar_sub'.tr(),
          value: prefs.islandShowAzkar,
          onChanged: cubit.setIslandShowAzkar,
        ),
        if (prefs.islandMode == WindowsIslandMode.alwaysCompact &&
            prefs.islandShowAzkar) ...[
          Gap(4.h.clamp(3.0, 6.0)),
          CustomSwitcherTile(
            icon: Icons.unfold_more_rounded,
            title: 'win_island_auto_open_azkar_title'.tr(),
            subtitle: 'win_island_auto_open_azkar_sub'.tr(),
            value: prefs.islandAutoOpenAzkar,
            onChanged: cubit.setIslandAutoOpenAzkar,
          ),
        ],
        Gap(4.h.clamp(3.0, 6.0)),
        CustomSwitcherTile(
          icon: Icons.menu_book_rounded,
          title: 'win_island_spotlight_title'.tr(),
          subtitle: 'win_island_spotlight_sub'.tr(),
          value: prefs.islandShowSpiritualSpotlight,
          onChanged: cubit.setIslandShowSpiritualSpotlight,
        ),
        if (prefs.islandShowSpiritualSpotlight) ...[
          Gap(8.h.clamp(6.0, 10.0)),
          Text(
            'win_island_spotlight_interval'.tr(),
            style: TextStyle(
              fontSize: 12.sp.clamp(11.0, 13.5),
              fontWeight: FontWeight.w600,
              color: appColors.textMuted,
            ),
          ),
          Gap(6.h.clamp(4.0, 8.0)),
          CustomSegmentedControl(
            options: [
              'win_interval_15m'.tr(),
              'win_interval_30m'.tr(),
              'win_interval_60m'.tr(),
              'win_interval_120m'.tr(),
            ],
            selectedIndex: selectedIdx < 0 ? 1 : selectedIdx,
            onValueChanged: (i) =>
                cubit.setIslandSpotlightIntervalMinutes(_intervals[i]),
          ),
          Gap(6.h.clamp(4.0, 8.0)),
        ],
        CustomSwitcherTile(
          icon: Icons.star_outline_rounded,
          title: 'win_island_mini_title'.tr(),
          subtitle: 'win_island_mini_sub'.tr(),
          value: prefs.islandMinimized,
          onChanged: cubit.setIslandMinimized,
        ),
        Gap(4.h.clamp(3.0, 6.0)),
        CustomSwitcherTile(
          icon: Icons.opacity_rounded,
          title: 'win_island_idle_dim_title'.tr(),
          subtitle: 'win_island_idle_dim_sub'.tr(),
          value: prefs.islandIdleDimEnabled,
          onChanged: cubit.setIdleDimEnabled,
        ),
        Gap(4.h.clamp(3.0, 6.0)),
        CustomSwitcherTile(
          icon: Icons.keyboard_rounded,
          title: 'win_island_hotkeys_title'.tr(),
          subtitle: 'win_island_hotkeys_sub'.tr(),
          value: prefs.islandHotkeysEnabled,
          onChanged: cubit.setHotkeysEnabled,
        ),
        if (prefs.islandCustomXRatio >= 0) ...[
          Gap(8.h.clamp(6.0, 10.0)),
          CustomButton(
            text: 'win_island_recenter_btn'.tr(),
            icon: Icons.center_focus_strong_rounded,
            isOutlined: true,
            onPressed: () {
              AppHaptics.light();
              cubit.resetCustomPosition();
            },
          ).buttonAnimation(),
        ],
      ],
    );
  }
}
