import 'package:flutter/material.dart';

import '../utils/haptics.dart';

/// Branded Sanctuary pull-to-refresh indicator with tactile haptic feedback (AGENTS.md Rule 1.H).
class AppRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final double displacement;

  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.displacement = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator.adaptive(
      displacement: displacement,
      color: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.surface,
      onRefresh: () async {
        AppHaptics.medium();
        await onRefresh();
      },
      child: child,
    );
  }
}
