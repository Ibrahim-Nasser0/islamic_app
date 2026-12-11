import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:window_manager/window_manager.dart';

import '../../../routes/routes.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import '../../islamic/octagonal_icon_frame.dart';
import '../nav_item.dart';
import 'desktop_window_controls.dart';

/// Desktop (>= 1024 dp) integrated top navigation bar with pill tabs and optional Windows chrome.
class SanctuaryTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  final bool showWindowControls;

  const SanctuaryTopNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.showWindowControls = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final hasWinChrome = showWindowControls && Platform.isWindows;

    final bar = Container(
      decoration: BoxDecoration(
        color: appColors.navCapsuleBg.withValues(alpha: 0.97),
        border: Border(
          bottom: BorderSide(color: appColors.navCapsuleBorder, width: 1.0),
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                OctagonalIconFrame(
                  size: 32,
                  active: true,
                  child: Icon(
                    items.first.activeIcon ?? items.first.icon,
                    size: 15,
                    color: appColors.accentGold,
                  ),
                ),
                const Gap(10),
                Text(
                  'app_name'.tr(),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: appColors.textPrimary,
                  ),
                ),
                const Gap(20),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < items.length; i++) ...[
                            if (i > 0) const Gap(6),
                            _TopNavPill(
                              item: items[i],
                              active: i == currentIndex,
                              appColors: appColors,
                              onTap: () {
                                AppHaptics.selection();
                                onTap(i);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(12),
                TopNavActionIcon(
                  icon: Icons.insights_rounded,
                  tooltip: 'worship_dashboard_title'.tr(),
                  color: appColors.accentGold,
                  onTap: () => Navigator.pushNamed(context, Routes.worshipStats),
                ),
                const Gap(4),
                TopNavActionIcon(
                  icon: Icons.settings_rounded,
                  tooltip: 'settings'.tr(),
                  color: appColors.textPrimary,
                  onTap: () => Navigator.pushNamed(context, Routes.settings),
                ),
                if (hasWinChrome) ...[
                  const Gap(8),
                  Container(width: 1, height: 22, color: appColors.cardBorder),
                  const Gap(6),
                  const DesktopWindowControls(),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return hasWinChrome ? DragToMoveArea(child: bar) : bar;
  }
}

class _TopNavPill extends StatelessWidget {
  final NavItem item;
  final bool active;
  final AppThemeColors appColors;
  final VoidCallback onTap;

  const _TopNavPill({
    required this.item,
    required this.active,
    required this.appColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? appColors.navActivePillBg : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: active
              ? appColors.accentGold.withValues(alpha: 0.45)
              : Colors.transparent,
          width: 0.9,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? (item.activeIcon ?? item.icon) : item.icon,
                size: 17,
                color: active ? appColors.accentGold : appColors.textMuted,
              ),
              const Gap(7),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.bold : FontWeight.w500,
                  color: active ? appColors.accentGold : appColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
