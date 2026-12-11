import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import '../../islamic/rub_el_hizb_mark.dart';
import '../nav_item.dart';

/// Centered dark pill capsule grouping Desktop nav destinations separated by Rub el-Hizb jewels.
class DesktopNavPillGroup extends StatelessWidget {
  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DesktopNavPillGroup({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: appColors.cardBorder.withValues(alpha: 0.95),
          width: 0.9,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: RubElHizbMark(
                    size: 7,
                    color: appColors.accentGold.withValues(alpha: 0.42),
                  ),
                ),
              _CapsuleNavPill(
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
    );
  }
}

class _CapsuleNavPill extends StatelessWidget {
  final NavItem item;
  final bool active;
  final AppThemeColors appColors;
  final VoidCallback onTap;

  const _CapsuleNavPill({
    required this.item,
    required this.active,
    required this.appColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        hoverColor: appColors.accentGold.withValues(alpha: 0.08),
        onTap: onTap,
        child: AnimatedContainer(
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: active ? 14 : 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      appColors.emeraldBevelTop.withValues(alpha: 0.24),
                      appColors.navActivePillBg,
                    ],
                  )
                : null,
            border: Border.all(
              color: active
                  ? appColors.accentGold.withValues(alpha: 0.52)
                  : Colors.transparent,
              width: 0.9,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: appColors.accentGold.withValues(alpha: 0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? (item.activeIcon ?? item.icon) : item.icon,
                size: 15,
                color: active ? appColors.accentGold : appColors.textMuted,
              ),
              const Gap(6),
              Text(
                item.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? appColors.textPrimary : appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
