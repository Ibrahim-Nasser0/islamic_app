import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';

/// Compact icon button used inside Desktop [SanctuaryTopNavBar].
class TopNavActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const TopNavActionIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

/// Integrated Windows minimize / maximize-restore / close-to-tray title bar buttons.
class DesktopWindowControls extends StatelessWidget {
  const DesktopWindowControls({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TopNavActionIcon(
          icon: Icons.remove_rounded,
          tooltip: 'win_minimize'.tr(),
          color: appColors.textMuted,
          onTap: () => unawaited(windowManager.minimize()),
        ),
        TopNavActionIcon(
          icon: Icons.crop_square_rounded,
          tooltip: 'win_maximize'.tr(),
          color: appColors.textMuted,
          onTap: () => unawaited(_toggleMaximize()),
        ),
        TopNavActionIcon(
          icon: Icons.close_rounded,
          tooltip: 'win_close_to_tray'.tr(),
          color: theme.colorScheme.error,
          onTap: () => unawaited(windowManager.close()),
        ),
      ],
    );
  }

  Future<void> _toggleMaximize() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }
}
