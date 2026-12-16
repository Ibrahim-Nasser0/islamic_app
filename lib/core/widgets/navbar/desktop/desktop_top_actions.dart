import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../di/injection_container.dart' as di;
import '../../../routes/routes.dart';
import '../../../theme/theme_cubit.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import 'desktop_action_pills.dart';
import 'desktop_prayer_status_chip.dart';
import 'desktop_window_controls.dart';

/// Trailing utility cluster in Desktop top navbar: Ambient Prayer Chip, Theme toggle,
/// AR/EN toggle, semantic emerald Settings CTA, & Windows 11 window controls.
class DesktopTopActions extends StatelessWidget {
  final bool hasWinChrome;
  final bool showPrayerChip;
  final bool compactSettingsIconOnly;
  final VoidCallback? onTapHome;

  const DesktopTopActions({
    super.key,
    required this.hasWinChrome,
    this.showPrayerChip = false,
    this.compactSettingsIconOnly = false,
    this.onTapHome,
  });

  ThemeCubit? _resolveThemeCubit(BuildContext context) {
    final fromTree = context.read<ThemeCubit?>();
    if (fromTree != null) return fromTree;
    return di.sl.isRegistered<ThemeCubit>() ? di.sl<ThemeCubit>() : null;
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final ez = EasyLocalization.of(context);
    final isAr = (ez?.locale.languageCode ?? 'ar') == 'ar';
    final themeCubit = _resolveThemeCubit(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPrayerChip) ...[
          DesktopPrayerStatusChip(onTapHome: onTapHome),
          const Gap(6),
        ],
        if (themeCubit != null) ...[
          _ThemeTogglePill(cubit: themeCubit),
          const Gap(6),
        ],
        DesktopUtilityPill(
          icon: Icons.language_rounded,
          label: isAr ? 'EN' : 'ع',
          tooltip: 'switch_language_tooltip'.tr(),
          onTap: () {
            AppHaptics.selection();
            if (ez != null) {
              context.setLocale(isAr ? const Locale('en') : const Locale('ar'));
            }
          },
        ),
        const Gap(7),
        DesktopSettingsEmeraldPill(
          label: 'settings'.tr(),
          iconOnly: compactSettingsIconOnly,
          onTap: () {
            AppHaptics.light();
            Navigator.pushNamed(context, Routes.settings);
          },
        ),
        if (hasWinChrome) ...[
          const Gap(8),
          Container(width: 1, height: 20, color: appColors.cardBorder),
          const Gap(4),
          const DesktopWindowControls(),
        ],
      ],
    );
  }
}

class _ThemeTogglePill extends StatelessWidget {
  final ThemeCubit cubit;
  const _ThemeTogglePill({required this.cubit});

  @override
  Widget build(BuildContext context) {
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: cubit,
      builder: (context, _) {
        final tooltip = cubit.toggleTooltipKeyFor(platformBrightness).tr();
        return DesktopUtilityPill(
          icon: cubit.toggleIconFor(platformBrightness),
          tooltip: tooltip,
          onTap: () {
            AppHaptics.selection();
            cubit.toggleTheme(platformBrightness);
          },
        );
      },
    );
  }
}
