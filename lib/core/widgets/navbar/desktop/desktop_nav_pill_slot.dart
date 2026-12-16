import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../utils/extensions.dart';
import '../nav_item.dart';

/// Luminescent active pill backdrop with bottom gold hairline accent.
class DesktopActivePillBackdrop extends StatelessWidget {
  final AppThemeColors appColors;

  const DesktopActivePillBackdrop({super.key, required this.appColors});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            appColors.emeraldBevelTop.withValues(alpha: 0.26),
            appColors.navActivePillBg,
          ],
        ),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.48),
          width: 0.9,
        ),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          widthFactor: 0.42,
          child: Container(
            height: 1.6,
            margin: const EdgeInsets.only(bottom: 1.2),
            decoration: BoxDecoration(
              color: appColors.accentGold.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual tab destination inside [DesktopNavPillGroup] with hover state & shortcut hint.
class DesktopNavPillSlot extends StatefulWidget {
  final NavItem item;
  final int shortcutIndex;
  final bool active;
  final bool showFallbackBackdrop;
  final bool showLabel;
  final double hPad;
  final double fontSize;
  final AppThemeColors appColors;
  final VoidCallback onTap;

  const DesktopNavPillSlot({
    super.key,
    required this.item,
    required this.shortcutIndex,
    required this.active,
    required this.showFallbackBackdrop,
    required this.showLabel,
    required this.hPad,
    required this.fontSize,
    required this.appColors,
    required this.onTap,
  });

  @override
  State<DesktopNavPillSlot> createState() => _DesktopNavPillSlotState();
}

class _DesktopNavPillSlotState extends State<DesktopNavPillSlot> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.appColors;
    final iconColor = widget.active
        ? c.accentGold
        : (_hovered ? c.textPrimary : c.textMuted);
    final txtColor = widget.active
        ? c.textPrimary
        : (_hovered ? c.textPrimary : c.textSecondary);

    Widget child = Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.hPad, vertical: 6.5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.active
                ? (widget.item.activeIcon ?? widget.item.icon)
                : widget.item.icon,
            size: 15,
            color: iconColor,
          ),
          if (widget.showLabel) ...[
            const Gap(6),
            Text(
              widget.item.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: widget.fontSize,
                fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500,
                color: txtColor,
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.showFallbackBackdrop) {
      child = Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: DesktopActivePillBackdrop(appColors: c)),
          child,
        ],
      );
    } else if (_hovered && !widget.active) {
      child = DecoratedBox(
        decoration: BoxDecoration(
          color: c.accentGold.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(21),
        ),
        child: child,
      );
    }

    return Semantics(
      button: true,
      selected: widget.active,
      label: widget.item.label,
      child: Tooltip(
        message: '${widget.item.label} (Ctrl+${widget.shortcutIndex})',
        waitDuration: const Duration(milliseconds: 500),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: child,
          ),
        ),
      ),
    );
  }
}
