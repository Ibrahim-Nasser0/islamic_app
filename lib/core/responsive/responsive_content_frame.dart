import 'package:flutter/material.dart';

import 'responsive_spec.dart';

/// Centers and constrains child content using constraint-driven [ResponsiveSpec].
/// Automatically applies the active device & tier (`sm..xxl`) gutter and max width.
class ResponsiveContentFrame extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContentFrame({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = ResponsiveSpec.fromWidth(constraints.maxWidth);
        final effectiveMax = maxWidth ?? spec.contentMaxWidth;
        final resolvedPadding =
            padding ?? EdgeInsets.symmetric(horizontal: spec.horizontalGutter);

        if (constraints.maxWidth <= effectiveMax) {
          return Padding(padding: resolvedPadding, child: child);
        }

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: effectiveMax),
            child: Padding(padding: resolvedPadding, child: child),
          ),
        );
      },
    );
  }
}
