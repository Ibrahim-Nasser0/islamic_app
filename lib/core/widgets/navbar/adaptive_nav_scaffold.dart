import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../responsive/responsive_spec.dart';
import '../../responsive/window_size_class.dart';
import '../../utils/haptics.dart';
import '../custom_app_bar.dart';
import 'desktop/sanctuary_top_nav_bar.dart';
import 'mobile/morphing_nav_bar.dart';
import 'tablet/sanctuary_nav_rail.dart';

export 'nav_item.dart';

/// Unified 3-tier Adaptive Navigation Shell:
/// - Phone (`< 600 dp`): floating bottom [MorphingNavBar] + [CustomAppBar]
/// - Tablet (`600 – 1023 dp`): side [SanctuaryNavRail] + [CustomAppBar]
/// - Desktop (`>= 1024 dp`): integrated top [SanctuaryTopNavBar] + `Ctrl+1..5` shortcuts
class AdaptiveNavScaffold extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  final List<Widget> tabs;
  final AdaptiveNavMode? desktopNavOverride;
  final bool showDesktopWindowControls;

  const AdaptiveNavScaffold({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    required this.tabs,
    this.desktopNavOverride,
    this.showDesktopWindowControls = true,
  });

  AdaptiveNavMode _resolveMode(double width) {
    final natural = AdaptiveNavMode.fromWidth(width);
    if (natural == AdaptiveNavMode.bottomBar) return natural;
    return desktopNavOverride ?? natural;
  }

  Map<ShortcutActivator, VoidCallback> _buildDesktopShortcuts() {
    const keys = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
    ];
    final map = <ShortcutActivator, VoidCallback>{};
    for (var i = 0; i < items.length && i < keys.length; i++) {
      final target = i;
      map[SingleActivator(keys[i], control: true)] = () {
        AppHaptics.selection();
        onTap(target);
      };
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final mobileEntries = [
      for (var i = 0; i < items.length; i++)
        if (items[i].showInBottomBar) (index: i, item: items[i]),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = ResponsiveSpec.fromWidth(constraints.maxWidth);
        final mode = _resolveMode(constraints.maxWidth);
        final extendRail = spec.extendNavRail;
        final showBismillah =
            constraints.maxWidth >= 920 && constraints.maxHeight >= 640;

        final mobileSelectedSlot =
            mobileEntries.indexWhere((e) => e.index == currentIndex);
        final stackIndex = (mode == AdaptiveNavMode.bottomBar &&
                mobileSelectedSlot < 0 &&
                mobileEntries.isNotEmpty)
            ? mobileEntries.first.index
            : currentIndex;
        final bodyStack = IndexedStack(index: stackIndex, children: tabs);

        final scaffold = switch (mode) {
          AdaptiveNavMode.topBar => Scaffold(
              appBar: SanctuaryTopNavBar(
                currentIndex: currentIndex,
                items: items,
                onTap: onTap,
                showWindowControls: showDesktopWindowControls,
                showBismillah: showBismillah,
                spec: spec,
              ),
              body: bodyStack,
            ),
          AdaptiveNavMode.sideRail => Scaffold(
              appBar: const CustomAppBar(),
              body: Row(
                children: [
                  SanctuaryNavRail(
                    currentIndex: currentIndex,
                    items: items,
                    extended: extendRail,
                    onTap: onTap,
                  ),
                  Expanded(child: bodyStack),
                ],
              ),
            ),
          AdaptiveNavMode.bottomBar => Scaffold(
              extendBody: true,
              appBar: const CustomAppBar(),
              body: bodyStack,
              bottomNavigationBar: MorphingNavBar(
                currentIndex: mobileSelectedSlot >= 0 ? mobileSelectedSlot : 0,
                items: [for (final e in mobileEntries) e.item],
                onTap: (slot) => onTap(mobileEntries[slot].index),
              ),
            ),
        };

        if (mode == AdaptiveNavMode.bottomBar) return scaffold;

        return CallbackShortcuts(
          bindings: _buildDesktopShortcuts(),
          child: Focus(
            autofocus: true,
            canRequestFocus: true,
            child: scaffold,
          ),
        );
      },
    );
  }
}
