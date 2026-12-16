import 'responsive_spec.dart';
import 'window_size_class.dart';

/// Granular responsive profile for Desktop viewports (`>= 1024 dp`) across `sm`..`xxl`.
///
/// Breakpoints:
/// - `sm`:  `1024–1199 dp` (Small laptops, split desktop windows, large landscape tablets)
/// - `md`:  `1200–1399 dp` (Standard 13"–14" laptops: 1280×720 / 1366×768)
/// - `lg`:  `1400–1679 dp` (15"–16" laptops & HiDPI 1440–1600 wide windows)
/// - `xl`:  `1680–1919 dp` (Wide desktop monitors up to 1080p)
/// - `xxl`: `>= 1920 dp`   (Full HD maximized, 1440p, 4K, & Ultrawide displays)
abstract final class DesktopResponsiveSpec {
  static const double mdMin = 1200;
  static const double lgMin = 1400;
  static const double xlMin = 1680;
  static const double xxlMin = 1920;

  static ResponsiveSizeTier tierFor(double width) {
    if (width >= xxlMin) return ResponsiveSizeTier.xxl;
    if (width >= xlMin) return ResponsiveSizeTier.xl;
    if (width >= lgMin) return ResponsiveSizeTier.lg;
    if (width >= mdMin) return ResponsiveSizeTier.md;
    return ResponsiveSizeTier.sm;
  }

  static ResponsiveSpec resolve(double width) {
    final tier = tierFor(width);
    return switch (tier) {
      ResponsiveSizeTier.sm => ResponsiveSpec(
          deviceClass: WindowSizeClass.expanded,
          tier: tier,
          width: width,
          horizontalGutter: 28,
          cardPadding: 18,
          sectionGap: 20,
          contentMaxWidth: 1040,
          gridColumns: 3,
          fontScale: 1.00,
          extendNavRail: true,
          sidePanelWidth: 300,
        ),
      ResponsiveSizeTier.md => ResponsiveSpec(
          deviceClass: WindowSizeClass.expanded,
          tier: tier,
          width: width,
          horizontalGutter: 32,
          cardPadding: 20,
          sectionGap: 22,
          contentMaxWidth: 1180,
          gridColumns: 3,
          fontScale: 1.02,
          extendNavRail: true,
          sidePanelWidth: 340,
        ),
      ResponsiveSizeTier.lg => ResponsiveSpec(
          deviceClass: WindowSizeClass.expanded,
          tier: tier,
          width: width,
          horizontalGutter: 36,
          cardPadding: 22,
          sectionGap: 24,
          contentMaxWidth: 1280,
          gridColumns: 4,
          fontScale: 1.04,
          extendNavRail: true,
          sidePanelWidth: 370,
        ),
      ResponsiveSizeTier.xl => ResponsiveSpec(
          deviceClass: WindowSizeClass.expanded,
          tier: tier,
          width: width,
          horizontalGutter: 40,
          cardPadding: 22,
          sectionGap: 26,
          contentMaxWidth: 1380,
          gridColumns: 4,
          fontScale: 1.06,
          extendNavRail: true,
          sidePanelWidth: 400,
        ),
      ResponsiveSizeTier.xxl => ResponsiveSpec(
          deviceClass: WindowSizeClass.expanded,
          tier: tier,
          width: width,
          horizontalGutter: 48,
          cardPadding: 24,
          sectionGap: 28,
          contentMaxWidth: 1480,
          gridColumns: 4,
          fontScale: 1.08,
          extendNavRail: true,
          sidePanelWidth: 420,
        ),
    };
  }
}
