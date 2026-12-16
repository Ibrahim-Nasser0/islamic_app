import 'package:equatable/equatable.dart';

import 'desktop_responsive_spec.dart';
import 'mobile_responsive_spec.dart';
import 'tablet_responsive_spec.dart';
import 'window_size_class.dart';

/// Five granular size tiers applied within each device class (Mobile, Tablet, Desktop).
enum ResponsiveSizeTier {
  sm,
  md,
  lg,
  xl,
  xxl;

  /// Resolves a value with cascading mobile-first fallback (`xxl -> xl -> lg -> md -> sm`).
  T select<T>({required T sm, T? md, T? lg, T? xl, T? xxl}) => switch (this) {
        ResponsiveSizeTier.sm => sm,
        ResponsiveSizeTier.md => md ?? sm,
        ResponsiveSizeTier.lg => lg ?? md ?? sm,
        ResponsiveSizeTier.xl => xl ?? lg ?? md ?? sm,
        ResponsiveSizeTier.xxl => xxl ?? xl ?? lg ?? md ?? sm,
      };
}

/// Immutable, pure-Dart responsive metrics resolved from constraint width.
///
/// Combines the macro [deviceClass] (`compact` / `medium` / `expanded`) with the
/// micro [tier] (`sm` / `md` / `lg` / `xl` / `xxl`) from the corresponding device spec file.
class ResponsiveSpec extends Equatable {
  final WindowSizeClass deviceClass;
  final ResponsiveSizeTier tier;
  final double width;
  final double horizontalGutter;
  final double cardPadding;
  final double sectionGap;
  final double contentMaxWidth;
  final int gridColumns;
  final double fontScale;
  final bool extendNavRail;
  final double sidePanelWidth;

  const ResponsiveSpec({
    required this.deviceClass,
    required this.tier,
    required this.width,
    required this.horizontalGutter,
    required this.cardPadding,
    required this.sectionGap,
    required this.contentMaxWidth,
    required this.gridColumns,
    required this.fontScale,
    required this.extendNavRail,
    required this.sidePanelWidth,
  });

  /// Single Source of Truth resolver delegating to per-device responsive spec files.
  factory ResponsiveSpec.fromWidth(double width) {
    final safeWidth = width.isFinite ? width : 390.0;
    return switch (WindowSizeClass.fromWidth(safeWidth)) {
      WindowSizeClass.compact => MobileResponsiveSpec.resolve(safeWidth),
      WindowSizeClass.medium => TabletResponsiveSpec.resolve(safeWidth),
      WindowSizeClass.expanded => DesktopResponsiveSpec.resolve(safeWidth),
    };
  }

  bool get isMobile => deviceClass == WindowSizeClass.compact;
  bool get isTablet => deviceClass == WindowSizeClass.medium;
  bool get isDesktop => deviceClass == WindowSizeClass.expanded;

  /// Picks a value for the active [tier] with cascading fallback (`xxl -> xl -> lg -> md -> sm`).
  T tierValue<T>({required T sm, T? md, T? lg, T? xl, T? xxl}) =>
      tier.select(sm: sm, md: md, lg: lg, xl: xl, xxl: xxl);

  @override
  List<Object?> get props => [
        deviceClass,
        tier,
        horizontalGutter,
        cardPadding,
        sectionGap,
        contentMaxWidth,
        gridColumns,
        fontScale,
        extendNavRail,
        sidePanelWidth,
      ];
}
