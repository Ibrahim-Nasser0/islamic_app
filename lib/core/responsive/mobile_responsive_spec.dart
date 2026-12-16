import 'responsive_spec.dart';
import 'window_size_class.dart';

/// Granular responsive profile for Mobile viewports (`< 600 dp`) across `sm`..`xxl`.
///
/// Breakpoints:
/// - `sm`:  `< 360 dp`  (Compact phones, iPhone SE, Galaxy Fold cover, split-screen)
/// - `md`:  `360–399 dp` (Standard smartphones: 375 / 390 / 393 dp)
/// - `lg`:  `400–449 dp` (Large / Pro Max / Ultra smartphones: 412 / 430 dp)
/// - `xl`:  `450–519 dp` (Phablets & narrow unfolded screens)
/// - `xxl`: `520–599 dp` (Wide foldables & landscape compact viewports)
abstract final class MobileResponsiveSpec {
  static const double mdMin = 360;
  static const double lgMin = 400;
  static const double xlMin = 450;
  static const double xxlMin = 520;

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
          deviceClass: WindowSizeClass.compact,
          tier: tier,
          width: width,
          horizontalGutter: 12,
          cardPadding: 12,
          sectionGap: 14,
          contentMaxWidth: double.infinity,
          gridColumns: 2,
          fontScale: 0.94,
          extendNavRail: false,
          sidePanelWidth: 0,
        ),
      ResponsiveSizeTier.md => ResponsiveSpec(
          deviceClass: WindowSizeClass.compact,
          tier: tier,
          width: width,
          horizontalGutter: 16,
          cardPadding: 14,
          sectionGap: 16,
          contentMaxWidth: double.infinity,
          gridColumns: 2,
          fontScale: 1.00,
          extendNavRail: false,
          sidePanelWidth: 0,
        ),
      ResponsiveSizeTier.lg => ResponsiveSpec(
          deviceClass: WindowSizeClass.compact,
          tier: tier,
          width: width,
          horizontalGutter: 18,
          cardPadding: 16,
          sectionGap: 18,
          contentMaxWidth: double.infinity,
          gridColumns: 2,
          fontScale: 1.03,
          extendNavRail: false,
          sidePanelWidth: 0,
        ),
      ResponsiveSizeTier.xl => ResponsiveSpec(
          deviceClass: WindowSizeClass.compact,
          tier: tier,
          width: width,
          horizontalGutter: 20,
          cardPadding: 16,
          sectionGap: 20,
          contentMaxWidth: double.infinity,
          gridColumns: 3,
          fontScale: 1.05,
          extendNavRail: false,
          sidePanelWidth: 0,
        ),
      ResponsiveSizeTier.xxl => ResponsiveSpec(
          deviceClass: WindowSizeClass.compact,
          tier: tier,
          width: width,
          horizontalGutter: 22,
          cardPadding: 18,
          sectionGap: 20,
          contentMaxWidth: 560,
          gridColumns: 3,
          fontScale: 1.06,
          extendNavRail: false,
          sidePanelWidth: 0,
        ),
    };
  }
}
