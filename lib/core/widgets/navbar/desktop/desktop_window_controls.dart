import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:window_manager/window_manager.dart';

import '../../../di/injection_container.dart' as di;
import '../../../services/windows/windows_desktop_cubit.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';

/// Windows 11-grade minimize / maximize-restore / close buttons with live state tracking.
class DesktopWindowControls extends StatefulWidget {
  const DesktopWindowControls({super.key});

  @override
  State<DesktopWindowControls> createState() => _DesktopWindowControlsState();
}

class _DesktopWindowControlsState extends State<DesktopWindowControls>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isWindows) {
      windowManager.addListener(this);
      unawaited(_syncMaximized());
    }
  }

  Future<void> _syncMaximized() async {
    try {
      final max = await windowManager.isMaximized();
      if (mounted && max != _isMaximized) setState(() => _isMaximized = max);
    } catch (e) {
      debugPrint('[DesktopWindowControls] isMaximized check skipped: $e');
    }
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

  @override
  void dispose() {
    if (Platform.isWindows) windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _toggleMaximize() async {
    try {
      if (await windowManager.isMaximized()) {
        await windowManager.unmaximize();
      } else {
        await windowManager.maximize();
      }
    } catch (e) {
      debugPrint('[DesktopWindowControls] toggleMaximize failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final minToTray = di.sl.isRegistered<WindowsDesktopCubit>()
        ? di.sl<WindowsDesktopCubit>().state.minimizeToTrayOnClose
        : true;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _WinControlButton(
          icon: Icons.remove_rounded,
          iconSize: 17,
          tooltip: 'win_minimize'.tr(),
          onTap: () => unawaited(windowManager.minimize()),
        ),
        const Gap(2),
        _WinControlButton(
          icon: _isMaximized
              ? Icons.filter_none_rounded
              : Icons.crop_square_rounded,
          iconSize: _isMaximized ? 14.5 : 16.5,
          tooltip: (_isMaximized ? 'win_restore' : 'win_maximize').tr(),
          onTap: () => unawaited(_toggleMaximize()),
        ),
        const Gap(2),
        _WinControlButton(
          icon: Icons.close_rounded,
          iconSize: 17.5,
          tooltip: (minToTray ? 'win_close_to_tray' : 'win_close_app').tr(),
          isDangerOnHover: true,
          onTap: () => unawaited(windowManager.close()),
        ),
      ],
    );
  }
}

class _WinControlButton extends StatefulWidget {
  final IconData icon;
  final double iconSize;
  final String tooltip;
  final bool isDangerOnHover;
  final VoidCallback onTap;

  const _WinControlButton({
    required this.icon,
    required this.iconSize,
    required this.tooltip,
    required this.onTap,
    this.isDangerOnHover = false,
  });

  @override
  State<_WinControlButton> createState() => _WinControlButtonState();
}

class _WinControlButtonState extends State<_WinControlButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final dangerActive = widget.isDangerOnHover && _hovered;

    final bgColor = dangerActive
        ? theme.colorScheme.error
        : (_hovered
            ? appColors.surfaceSubtle
            : Colors.transparent);
    final fgColor = dangerActive
        ? theme.colorScheme.onError
        : (_hovered ? appColors.textPrimary : appColors.textMuted);

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.light();
              widget.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              width: 34,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(widget.icon, size: widget.iconSize, color: fgColor),
            ),
          ),
        ),
      ),
    );
  }
}
