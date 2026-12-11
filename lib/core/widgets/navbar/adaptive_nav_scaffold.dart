import 'package:flutter/material.dart';

import '../../responsive/responsive_spec.dart';
import '../../responsive/window_size_class.dart';
import '../custom_app_bar.dart';
import 'desktop/sanctuary_top_nav_bar.dart';
import 'mobile/morphing_nav_bar.dart';
import 'tablet/sanctuary_nav_rail.dart';

export 'nav_item.dart';

/// Unified 3-tier Adaptive Navigation Shell:
/// - Phone (`< 600 dp`): floating bottom [MorphingNavBar] + [CustomAppBar]
/// - Tablet (`600 – 1023 dp`): side [SanctuaryNavRail] + [CustomAppBar]
/// - Desktop (`>= 1024 dp`): integrated top [SanctuaryTopNavBar]
///
/// Optionally accepts [desktopNavOverride] so desktop users may pin Top Bar or Side Rail
/// when the viewport is wide (`>= 600 dp`) without breaking narrow-window fallback.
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

  @override
  Widget build(BuildContext context) {
    final bodyStack = IndexedStack(index: currentIndex, children: tabs);

    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = ResponsiveSpec.fromWidth(constraints.maxWidth);
        final mode = _resolveMode(constraints.maxWidth);
        final extendRail = spec.extendNavRail;

        return switch (mode) {
          AdaptiveNavMode.topBar => Scaffold(
              appBar: SanctuaryTopNavBar(
                currentIndex: currentIndex,
                items: items,
                onTap: onTap,
                showWindowControls: showDesktopWindowControls,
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
                currentIndex: currentIndex,
                items: items,
                onTap: onTap,
              ),
            ),
        };
      },
    );
  }
}
