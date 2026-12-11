import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'responsive_spec.dart';

/// Arranges [children] into 1..N columns based on parent constraints or explicit [columns].
class ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> children;
  final double twoColumnBreakpoint;
  final double horizontalSpacing;
  final double verticalSpacing;
  final int? columns;
  final bool useSpecColumns;

  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.twoColumnBreakpoint = 560,
    this.horizontalSpacing = 12,
    this.verticalSpacing = 0,
    this.columns,
    this.useSpecColumns = false,
  });

  int _resolveColumns(double maxWidth) {
    if (columns != null && columns! >= 1) return columns!;
    if (useSpecColumns) {
      final spec = ResponsiveSpec.fromWidth(maxWidth);
      if (spec.isMobile && maxWidth < twoColumnBreakpoint) return 1;
      return spec.gridColumns;
    }
    return maxWidth < twoColumnBreakpoint ? 1 : 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _resolveColumns(constraints.maxWidth);
        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += cols) {
          if (rows.isNotEmpty && verticalSpacing > 0) {
            rows.add(Gap(verticalSpacing));
          }
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < cols; c++) ...[
                  if (c > 0) Gap(horizontalSpacing),
                  Expanded(
                    child: (i + c < children.length)
                        ? children[i + c]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
