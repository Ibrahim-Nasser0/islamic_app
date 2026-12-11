import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:window_manager/window_manager.dart';

import '../../../theme/colors.dart';
import '../../../utils/extensions.dart';
import '../../islamic/gold_hairline_divider.dart';
import '../../islamic/octagonal_icon_frame.dart';
import '../nav_item.dart';
import 'desktop_bismillah_strip.dart';
import 'desktop_nav_pill_group.dart';
import 'desktop_top_actions.dart';

/// Desktop (>= 1024 dp) Celestial Sanctuary top bar mirroring the Noorak web header.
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
  Size get preferredSize => const Size.fromHeight(96);

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final hasWinChrome = showWindowControls && Platform.isWindows;
    final width = MediaQuery.sizeOf(context).width;
    final showTagline = width >= 1240;
    final hPad = width >= 1400 ? 28.0 : 18.0;

    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: appColors.navCapsuleBg.withValues(alpha: 0.98),
        boxShadow: appColors.cardShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DesktopBismillahStrip(),
            SizedBox(
              height: 58,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    _BrandLockup(
                      crestIcon: items.isNotEmpty
                          ? (items.first.activeIcon ?? items.first.icon)
                          : Icons.mosque_rounded,
                      showTagline: showTagline,
                      maxTaglineWidth: width >= 1400 ? 235 : 175,
                    ),
                    const Gap(16),
                    Expanded(
                      child: Center(
                        child: DesktopNavPillGroup(
                          items: items,
                          currentIndex: currentIndex,
                          onTap: onTap,
                        ),
                      ),
                    ),
                    const Gap(16),
                    DesktopTopActions(hasWinChrome: hasWinChrome),
                  ],
                ),
              ),
            ),
            const GoldHairlineDivider(jewelSize: 10),
          ],
        ),
      ),
    );

    return hasWinChrome ? DragToMoveArea(child: bar) : bar;
  }
}

class _BrandLockup extends StatelessWidget {
  final IconData crestIcon;
  final bool showTagline;
  final double maxTaglineWidth;

  const _BrandLockup({
    required this.crestIcon,
    required this.showTagline,
    required this.maxTaglineWidth,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OctagonalIconFrame(
          size: 38,
          active: true,
          child: Icon(crestIcon, size: 17, color: AppColors.accentLight),
        ),
        const Gap(10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'app_name'.tr(),
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: appColors.textPrimary,
                height: 1.15,
              ),
            ),
            if (showTagline)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxTaglineWidth),
                child: Text(
                  'splash_tagline'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: appColors.textMuted,
                    height: 1.25,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
