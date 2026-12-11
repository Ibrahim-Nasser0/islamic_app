import 'package:flutter/material.dart';

import 'responsive_spec.dart';

/// Three-tier adaptive window size classes aligned across Mobile, Tablet, and Desktop.
enum WindowSizeClass {
  /// Phones & narrow split-screen windows (< 600 dp).
  compact,

  /// Tablets & medium desktop windows (600 – 1023 dp).
  medium,

  /// Desktop & wide landscape tablets (>= 1024 dp).
  expanded;

  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;

  static WindowSizeClass fromWidth(double width) {
    if (width >= desktopBreakpoint) return WindowSizeClass.expanded;
    if (width >= tabletBreakpoint) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }
}

/// Primary adaptive navigation shell structure selected by viewport width.
enum AdaptiveNavMode {
  /// Floating bottom capsule (`MorphingNavBar`) for phones (< 600 dp).
  bottomBar,

  /// Side navigation rail (`SanctuaryNavRail`) for tablets (600 – 1023 dp).
  sideRail,

  /// Integrated top bar (`SanctuaryTopNavBar`) for desktops (>= 1024 dp).
  topBar;

  static AdaptiveNavMode fromWidth(double width) =>
      switch (WindowSizeClass.fromWidth(width)) {
        WindowSizeClass.compact => AdaptiveNavMode.bottomBar,
        WindowSizeClass.medium => AdaptiveNavMode.sideRail,
        WindowSizeClass.expanded => AdaptiveNavMode.topBar,
      };
}

/// Pure extension on [BuildContext] exposing the unified [ResponsiveSpec] & layout helpers.
/// Zero `isDark` — layout only, no theme conditionals.
extension WindowSizeExtension on BuildContext {
  /// Full per-device responsive profile (`Mobile` / `Tablet` / `Desktop` × `sm..xxl`).
  ResponsiveSpec get responsive =>
      ResponsiveSpec.fromWidth(MediaQuery.sizeOf(this).width);

  ResponsiveSizeTier get responsiveTier => responsive.tier;

  WindowSizeClass get windowSize => responsive.deviceClass;

  AdaptiveNavMode get adaptiveNavMode =>
      AdaptiveNavMode.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isMobileWidth => windowSize == WindowSizeClass.compact;
  bool get isTabletWidth => windowSize == WindowSizeClass.medium;
  bool get isDesktopWidth => windowSize == WindowSizeClass.expanded;

  /// True when the floating bottom bar is NOT active (tablet rail or desktop top bar).
  bool get usesNavRail => adaptiveNavMode != AdaptiveNavMode.bottomBar;

  /// True when device shortest side >= 600dp (tablet-class).
  bool get isTablet => MediaQuery.sizeOf(this).shortestSide >= 600;

  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  bool get isNarrowPhone =>
      isMobileWidth && responsiveTier == ResponsiveSizeTier.sm;

  /// Maximum content width delegated to the active device's responsive spec.
  double get contentMaxWidth => responsive.contentMaxWidth;

  /// Horizontal gutter delegated to the active device's responsive spec.
  double get horizontalGutter => responsive.horizontalGutter;

  /// Dynamic bottom clearance for floating bottom nav on phones,
  /// or standard bottom inset padding on tablet rail & desktop top bar.
  double bottomNavClearance({double navBarHeight = 76}) {
    final systemBottom = MediaQuery.paddingOf(this).bottom;
    if (adaptiveNavMode != AdaptiveNavMode.bottomBar) {
      return systemBottom + 24;
    }
    return navBarHeight + systemBottom + 20;
  }
}
