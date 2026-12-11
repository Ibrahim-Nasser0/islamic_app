import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/responsive/responsive_spec.dart';
import 'package:islamic_app/core/services/windows/windows_desktop_cubit.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/utils/haptics.dart';
import 'package:islamic_app/features/settings/presentation/cubit/settings_state.dart';

import '../../../../../../core/di/injection_container.dart' as di;

import '../settings_about_card.dart';
import '../settings_appearance_card.dart';
import '../settings_desktop_card.dart';
import '../settings_shared_slots.dart';
import '../settings_worship_section.dart';

/// Desktop (>= 1024 dp) 2-Column Settings Studio:
/// Sticky navigation sidebar + focused right pane (`sm..xxl`).
class SettingsDesktopLayout extends StatefulWidget {
  final SettingsState state;
  final bool isAr;
  final ResponsiveSpec spec;

  const SettingsDesktopLayout({
    super.key,
    required this.state,
    required this.isAr,
    required this.spec,
  });

  @override
  State<SettingsDesktopLayout> createState() => _SettingsDesktopLayoutState();
}

class _SettingsDesktopLayoutState extends State<SettingsDesktopLayout> {
  int _selectedSection = 0;

  bool get _hasDesktopCard =>
      Platform.isWindows && di.sl.isRegistered<WindowsDesktopCubit>();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final sidebarWidth = widget.spec.tierValue<double>(sm: 260, md: 280, lg: 300);

    final sections = <({String key, IconData icon, String title, Widget child})>[
      (
        key: 'worship',
        icon: Icons.notifications_active_rounded,
        title: 'worship_and_alerts'.tr(),
        child: SettingsWorshipSection(state: widget.state, isAr: widget.isAr),
      ),
      if (_hasDesktopCard)
        (
          key: 'desktop',
          icon: Icons.desktop_windows_rounded,
          title: 'win_desktop_section'.tr(),
          child: const SettingsDesktopCard(),
        ),
      (
        key: 'appearance',
        icon: Icons.palette_outlined,
        title: 'atmosphere_and_language'.tr(),
        child: const SettingsAppearanceCard(),
      ),
      (
        key: 'about',
        icon: Icons.info_outline_rounded,
        title: 'good_deeds_and_sharing'.tr(),
        child: const SettingsAboutCard(),
      ),
    ];

    final activeIdx = _selectedSection.clamp(0, sections.length - 1);
    final active = sections[activeIdx];

    return Row(
      children: [
        Container(
          width: sidebarWidth,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: BorderDirectional(
              end: BorderSide(color: appColors.cardBorder, width: 0.9),
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              for (int i = 0; i < sections.length; i++) ...[
                _DesktopSectionNavTile(
                  icon: sections[i].icon,
                  title: sections[i].title,
                  selected: i == activeIdx,
                  onTap: () {
                    AppHaptics.selection();
                    setState(() => _selectedSection = i);
                  },
                ),
                const Gap(6),
              ],
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(
              horizontal: widget.spec.horizontalGutter,
              vertical: 18,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsHeroSlot(state: widget.state, isAr: widget.isAr),
                    Gap(widget.spec.sectionGap),
                    SettingsSectionHeading(title: active.title),
                    const Gap(12),
                    active.child,
                    const Gap(28),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopSectionNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopSectionNavTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Material(
      color: selected ? appColors.navActivePillBg : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? appColors.accentGold.withValues(alpha: 0.48)
              : appColors.cardBorder.withValues(alpha: 0.55),
          width: 0.9,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? appColors.accentGold : appColors.textMuted,
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? appColors.accentGold : appColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
