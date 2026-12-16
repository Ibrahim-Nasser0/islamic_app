import 'responsive_spec.dart';
import 'window_size_class.dart';

/// Granular responsive profile for Tablet viewports (`600 – 1023 dp`) across `sm`..`xxl`.
///
/// Breakpoints:
/// - `sm`:  `600–699 dp`  (Unfolded foldables & 7"–8" small tablets)
/// - `md`:  `700–799 dp`  (iPad Mini / standard portrait tablets: 744–768 dp)
/// - `lg`:  `800–879 dp`  (10"–11" portrait tablets: 800–834 dp — extends Side Rail)
/// - `xl`:  `880–959 dp`  (12.9" portrait & mid landscape tablets)
/// - `xxl`: `960–1023 dp` (Wide tablets / medium desktop windows approaching Top Bar)
abstract final class TabletResponsiveSpec {
  static const double mdMin = 700;
  static const double lgMin = 800;
  static const double xlMin = 880;
  static const double xxlMin = 960;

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
          deviceClass: WindowSizeClass.medium,
          tier: tier,
          width: width,
          horizontalGutter: 20,
          cardPadding: 16,
          sectionGap: 18,
          contentMaxWidth: 640,
          gridColumns: 2,
          fontScale: 1.02,
          extendNavRail: false,
          sidePanelWidth: 240,
        ),
      ResponsiveSizeTier.md => ResponsiveSpec(
          deviceClass: WindowSizeClass.medium,
          tier: tier,
          width: width,
          horizontalGutter: 24,
          cardPadding: 18,
          sectionGap: 20,
          contentMaxWidth: 720,
          gridColumns: 2,
          fontScale: 1.04,
          extendNavRail: false,
          sidePanelWidth: 260,
        ),
      ResponsiveSizeTier.lg => ResponsiveSpec(
          deviceClass: WindowSizeClass.medium,
          tier: tier,
          width: width,
          horizontalGutter: 24,
          cardPadding: 18,
          sectionGap: 22,
          contentMaxWidth: 800,
          gridColumns: 3,
          fontScale: 1.05,
          extendNavRail: true,
          sidePanelWidth: 280,
        ),
      ResponsiveSizeTier.xl => ResponsiveSpec(
          deviceClass: WindowSizeClass.medium,
          tier: tier,
          width: width,
          horizontalGutter: 28,
          cardPadding: 20,
          sectionGap: 22,
          contentMaxWidth: 880,
          gridColumns: 3,
          fontScale: 1.06,
          extendNavRail: true,
          sidePanelWidth: 300,
        ),
      ResponsiveSizeTier.xxl => ResponsiveSpec(
          deviceClass: WindowSizeClass.medium,
          tier: tier,
          width: width,
          horizontalGutter: 28,
          cardPadding: 20,
          sectionGap: 24,
          contentMaxWidth: 960,
          gridColumns: 3,
          fontScale: 1.08,
          extendNavRail: true,
          sidePanelWidth: 320,
        ),
    };
  }
}
