import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../features/home/views/widgets/home_staggered_entry.dart';
import '../../../routes/routes.dart';
import '../../../theme/colors.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import 'desktop_window_controls.dart';

/// End action cluster in Desktop top navbar: AR/EN toggle pill, emerald Settings CTA, & window chrome.
class DesktopTopActions extends StatelessWidget {
  final bool hasWinChrome;

  const DesktopTopActions({super.key, required this.hasWinChrome});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final ez = EasyLocalization.of(context);
    final isAr = (ez?.locale.languageCode ?? 'ar') == 'ar';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LanguageTogglePill(
          label: isAr ? 'EN' : 'ع',
          tooltip: 'switch_language_tooltip'.tr(),
          onTap: () {
            AppHaptics.selection();
            if (ez != null) {
              context.setLocale(
                isAr ? const Locale('en') : const Locale('ar'),
              );
            }
          },
        ),
        const Gap(8),
        _SettingsEmeraldPill(
          label: 'settings'.tr(),
          onTap: () {
            AppHaptics.light();
            Navigator.pushNamed(context, Routes.settings);
          },
        ),
        if (hasWinChrome) ...[
          const Gap(10),
          Container(width: 1, height: 22, color: appColors.cardBorder),
          const Gap(4),
          const DesktopWindowControls(),
        ],
      ],
    );
  }
}

class _LanguageTogglePill extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _LanguageTogglePill({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            hoverColor: appColors.accentGold.withValues(alpha: 0.08),
            onTap: onTap,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: appColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: 15,
                    color: appColors.accentGold,
                  ),
                  const Gap(6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: appColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsEmeraldPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SettingsEmeraldPill({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: TactilePressScale(
          builder: (_, onHighlight) => Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(13),
              onHighlightChanged: onHighlight,
              onTap: onTap,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      appColors.emeraldBevelTop,
                      appColors.emeraldBevelBottom,
                    ],
                  ),
                  border: Border.all(
                    color: appColors.accentGold.withValues(alpha: 0.55),
                    width: 0.95,
                  ),
                  boxShadow: appColors.cardShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.settings_rounded,
                      size: 16,
                      color: AppColors.accentLight,
                    ),
                    const Gap(7),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.quranPage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
