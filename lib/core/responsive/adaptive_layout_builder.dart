import 'package:flutter/material.dart';

import 'responsive_spec.dart';
import 'window_size_class.dart';

typedef AdaptiveWidgetBuilder = Widget Function(
  BuildContext context,
  BoxConstraints constraints,
);

typedef ResponsiveWidgetBuilder = Widget Function(
  BuildContext context,
  BoxConstraints constraints,
  ResponsiveSpec spec,
);

/// Per-device granular builder slot supporting all 5 tiers (`sm`, `md`, `lg`, `xl`, `xxl`).
///
/// You only need to supply the tiers that differ (for example on Tablet you might pass
/// only `sm` and `lg`). Missing tiers cascade cleanly downward (`xxl -> xl -> lg -> md -> sm`)
/// and fall back to [fallback] (or the nearest defined tier) so every viewport is always covered.
class AdaptiveTierSlot {
  final ResponsiveWidgetBuilder? sm;
  final ResponsiveWidgetBuilder? md;
  final ResponsiveWidgetBuilder? lg;
  final ResponsiveWidgetBuilder? xl;
  final ResponsiveWidgetBuilder? xxl;
  final ResponsiveWidgetBuilder? fallback;

  const AdaptiveTierSlot({
    this.sm,
    this.md,
    this.lg,
    this.xl,
    this.xxl,
    this.fallback,
  }) : assert(
          sm != null ||
              md != null ||
              lg != null ||
              xl != null ||
              xxl != null ||
              fallback != null,
          'At least one tier builder or fallback must be provided.',
        );

  /// Convenience slot when all 5 tiers of a device share one responsive builder.
  const AdaptiveTierSlot.all(ResponsiveWidgetBuilder builder)
      : sm = builder,
        md = null,
        lg = null,
        xl = null,
        xxl = null,
        fallback = builder;

  /// Resolves the best matching builder for [tier] with cascading fallback.
  ResponsiveWidgetBuilder? resolve(ResponsiveSizeTier tier) {
    final downward = switch (tier) {
      ResponsiveSizeTier.sm => sm ?? fallback,
      ResponsiveSizeTier.md => md ?? sm ?? fallback,
      ResponsiveSizeTier.lg => lg ?? md ?? sm ?? fallback,
      ResponsiveSizeTier.xl => xl ?? lg ?? md ?? sm ?? fallback,
      ResponsiveSizeTier.xxl => xxl ?? xl ?? lg ?? md ?? sm ?? fallback,
    };
    return downward ?? sm ?? md ?? lg ?? xl ?? xxl ?? fallback;
  }
}

/// Constraint-driven Adaptive & Responsive Layout Builder.
///
/// Supports three clean modes:
/// 1. Default `AdaptiveLayoutBuilder(mobile:, tablet:, desktop:)` for simple 3-tier shells.
/// 2. `AdaptiveLayoutBuilder.tiered(mobile:, tablet:, desktop:)` for per-device `sm..xxl` control
///    with full [ResponsiveSpec] passed to every builder.
/// 3. `AdaptiveLayoutBuilder.spec(builder:)` for shared responsive widgets reading [ResponsiveSpec].
class AdaptiveLayoutBuilder extends StatelessWidget {
  final AdaptiveTierSlot _mobile;
  final AdaptiveTierSlot? _tablet;
  final AdaptiveTierSlot? _desktop;

  AdaptiveLayoutBuilder({
    super.key,
    required AdaptiveWidgetBuilder mobile,
    AdaptiveWidgetBuilder? tablet,
    AdaptiveWidgetBuilder? desktop,
  })  : _mobile = AdaptiveTierSlot.all((c, bx, _) => mobile(c, bx)),
        _tablet = tablet != null
            ? AdaptiveTierSlot.all((c, bx, _) => tablet(c, bx))
            : null,
        _desktop = desktop != null
            ? AdaptiveTierSlot.all((c, bx, _) => desktop(c, bx))
            : null;

  const AdaptiveLayoutBuilder.tiered({
    super.key,
    required AdaptiveTierSlot mobile,
    AdaptiveTierSlot? tablet,
    AdaptiveTierSlot? desktop,
  })  : _mobile = mobile,
        _tablet = tablet,
        _desktop = desktop;

  AdaptiveLayoutBuilder.spec({
    super.key,
    required ResponsiveWidgetBuilder builder,
  })  : _mobile = AdaptiveTierSlot.all(builder),
        _tablet = null,
        _desktop = null;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = ResponsiveSpec.fromWidth(constraints.maxWidth);
        final slot = switch (spec.deviceClass) {
          WindowSizeClass.expanded => _desktop ?? _tablet ?? _mobile,
          WindowSizeClass.medium => _tablet ?? _mobile,
          WindowSizeClass.compact => _mobile,
        };
        final builder = slot.resolve(spec.tier) ?? _mobile.resolve(spec.tier)!;
        return builder(context, constraints, spec);
      },
    );
  }
}
