import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../../../responsive/responsive_spec.dart';
import '../../../utils/extensions.dart';
import '../../islamic/gold_hairline_divider.dart';
import '../nav_item.dart';
import 'desktop_bismillah_strip.dart';
import 'desktop_brand_lockup.dart';
import 'desktop_nav_pill_group.dart';
import 'desktop_top_actions.dart';

enum _BarSlot { brand, nav, actions }

/// Desktop (`>= 1024 dp`, `sm`..`xxl`) Celestial Sanctuary top navigation bar v2:
/// - True optical centering via [_BalancedTopBarDelegate] with collision-safe clamping.
/// - Background `DragToMoveArea` that never intercepts interactive pills or buttons.
class SanctuaryTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  final bool showWindowControls;
  final bool showBismillah;
  final ResponsiveSpec? spec;

  const SanctuaryTopNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.showWindowControls = true,
    this.showBismillah = true,
    this.spec,
  });

  @override
  Size get preferredSize => Size.fromHeight(showBismillah ? 92 : 70);

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final hasWinChrome = showWindowControls && Platform.isWindows;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final effectiveSpec = spec ?? ResponsiveSpec.fromWidth(viewportWidth);
    final width = effectiveSpec.width;
    final hPad = effectiveSpec.isDesktop
        ? effectiveSpec.tierValue<double>(sm: 16, md: 22, lg: 28, xl: 32, xxl: 36)
        : 14.0;
    final isOnHome = currentIndex == 0;
    final showPrayerChip = !isOnHome && width >= 1220;
    final textDir = Directionality.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: appColors.navCapsuleBg.withValues(alpha: 0.98),
        boxShadow: appColors.cardShadow,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (showBismillah)
              DesktopBismillahStrip(enableWindowDrag: hasWinChrome),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasWinChrome)
                    const Positioned.fill(
                      child: DragToMoveArea(
                        child: ColoredBox(color: Colors.transparent),
                      ),
                    ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1680),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: CustomMultiChildLayout(
                          delegate: _BalancedTopBarDelegate(textDir),
                          children: [
                            LayoutId(
                              id: _BarSlot.brand,
                              child: DesktopBrandLockup(
                                crestIcon: items.isNotEmpty
                                    ? (items.first.activeIcon ?? items.first.icon)
                                    : Icons.mosque_rounded,
                                spec: effectiveSpec,
                                isOnHome: isOnHome,
                                onTapHome: () => onTap(0),
                              ),
                            ),
                            LayoutId(
                              id: _BarSlot.nav,
                              child: DesktopNavPillGroup(
                                items: items,
                                currentIndex: currentIndex,
                                onTap: onTap,
                                spec: effectiveSpec,
                              ),
                            ),
                            LayoutId(
                              id: _BarSlot.actions,
                              child: DesktopTopActions(
                                hasWinChrome: hasWinChrome,
                                showPrayerChip: showPrayerChip,
                                compactSettingsIconOnly: width < 1024,
                                onTapHome: () => onTap(0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const GoldHairlineDivider(jewelSize: 10),
          ],
        ),
      ),
    );
  }
}

class _BalancedTopBarDelegate extends MultiChildLayoutDelegate {
  final TextDirection textDirection;
  _BalancedTopBarDelegate(this.textDirection);

  @override
  void performLayout(Size size) {
    const gap = 12.0;
    final h = size.height;
    final brandSz = hasChild(_BarSlot.brand)
        ? layoutChild(
            _BarSlot.brand,
            BoxConstraints(maxWidth: size.width * 0.28, maxHeight: h),
          )
        : Size.zero;
    final actSz = hasChild(_BarSlot.actions)
        ? layoutChild(
            _BarSlot.actions,
            BoxConstraints(maxWidth: size.width * 0.42, maxHeight: h),
          )
        : Size.zero;

    final maxSide = math.max(brandSz.width, actSz.width);
    final symNavW = size.width - (maxSide + gap) * 2;
    final maxNavW = symNavW >= 320.0
        ? symNavW
        : math.max(80.0, size.width - brandSz.width - actSz.width - gap * 2);
    final navSz = hasChild(_BarSlot.nav)
        ? layoutChild(
            _BarSlot.nav,
            BoxConstraints(maxWidth: maxNavW, maxHeight: h),
          )
        : Size.zero;

    final isRtl = textDirection == TextDirection.rtl;
    final leftSz = isRtl ? actSz : brandSz;
    final rightSz = isRtl ? brandSz : actSz;

    if (hasChild(_BarSlot.brand)) {
      final bx = isRtl ? (size.width - brandSz.width) : 0.0;
      positionChild(_BarSlot.brand, Offset(bx, (h - brandSz.height) * 0.5));
    }
    if (hasChild(_BarSlot.actions)) {
      final ax = isRtl ? 0.0 : (size.width - actSz.width);
      positionChild(_BarSlot.actions, Offset(ax, (h - actSz.height) * 0.5));
    }
    if (hasChild(_BarSlot.nav)) {
      final idealX = (size.width - navSz.width) * 0.5;
      final minX = leftSz.width + gap;
      final maxX = math.max(minX, size.width - rightSz.width - gap - navSz.width);
      final nx = idealX.clamp(minX, maxX);
      positionChild(_BarSlot.nav, Offset(nx, (h - navSz.height) * 0.5));
    }
  }

  @override
  bool shouldRelayout(covariant _BalancedTopBarDelegate old) =>
      old.textDirection != textDirection;
}
