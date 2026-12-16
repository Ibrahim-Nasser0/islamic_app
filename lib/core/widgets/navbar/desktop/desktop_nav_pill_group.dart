import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../responsive/responsive_spec.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import '../nav_item.dart';
import 'desktop_nav_pill_slot.dart';

/// Centered Desktop navigation capsule with a smooth sliding active indicator,
/// bottom gold luminescence hairline, & tier-aware spacing (zero FittedBox distortion).
class DesktopNavPillGroup extends StatefulWidget {
  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final ResponsiveSpec? spec;

  const DesktopNavPillGroup({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.spec,
  });

  @override
  State<DesktopNavPillGroup> createState() => _DesktopNavPillGroupState();
}

class _DesktopNavPillGroupState extends State<DesktopNavPillGroup> {
  final GlobalKey _stackKey = GlobalKey();
  late List<GlobalKey> _tabKeys;
  Rect? _pillRect;
  double _lastMeasuredWidth = 0;

  @override
  void initState() {
    super.initState();
    _syncKeys();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant DesktopNavPillGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) _syncKeys();
    if (oldWidget.currentIndex != widget.currentIndex ||
        oldWidget.items.length != widget.items.length ||
        oldWidget.spec?.width != widget.spec?.width) {
      _scheduleMeasure();
    }
  }

  void _syncKeys() {
    _tabKeys = List.generate(widget.items.length, (_) => GlobalKey());
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActivePill());
  }

  void _measureActivePill() {
    if (!mounted ||
        widget.currentIndex < 0 ||
        widget.currentIndex >= _tabKeys.length) {
      return;
    }
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final tabBox = _tabKeys[widget.currentIndex]
        .currentContext
        ?.findRenderObject() as RenderBox?;
    if (stackBox == null ||
        tabBox == null ||
        !stackBox.hasSize ||
        !tabBox.hasSize) {
      return;
    }
    final offset = tabBox.localToGlobal(Offset.zero, ancestor: stackBox);
    final next = offset & tabBox.size;
    if (_pillRect == null ||
        (_pillRect!.left - next.left).abs() > 0.5 ||
        (_pillRect!.width - next.width).abs() > 0.5) {
      setState(() => _pillRect = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final effectiveSpec = widget.spec ??
        ResponsiveSpec.fromWidth(MediaQuery.sizeOf(context).width);
    if ((effectiveSpec.width - _lastMeasuredWidth).abs() > 1.0) {
      _lastMeasuredWidth = effectiveSpec.width;
      _scheduleMeasure();
    }

    final isNarrowOverride = effectiveSpec.width < 1024;
    final showDiamonds = effectiveSpec.width >= 1200;
    final hPad = effectiveSpec.width >= 1400
        ? 14.0
        : (effectiveSpec.width >= 1200 ? 11.5 : 9.5);
    final fontSize = effectiveSpec.width >= 1400 ? 13.0 : 12.2;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final rect = _pillRect;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: appColors.cardBorder.withValues(alpha: 0.95),
          width: 0.9,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Stack(
          key: _stackKey,
        alignment: Alignment.centerLeft,
        children: [
          if (rect != null)
            AnimatedPositioned(
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              left: rect.left,
              top: rect.top,
              width: rect.width,
              height: rect.height,
              child: DesktopActivePillBackdrop(appColors: appColors),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < widget.items.length; i++) ...[
                if (i > 0 && showDiamonds)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: 3.6,
                        height: 3.6,
                        color: appColors.accentGold.withValues(alpha: 0.28),
                      ),
                    ),
                  ),
                DesktopNavPillSlot(
                  key: _tabKeys[i],
                  item: widget.items[i],
                  shortcutIndex: i + 1,
                  active: i == widget.currentIndex,
                  showFallbackBackdrop:
                      rect == null && i == widget.currentIndex,
                  showLabel: !isNarrowOverride || i == widget.currentIndex,
                  hPad: hPad,
                  fontSize: fontSize,
                  appColors: appColors,
                  onTap: () {
                    AppHaptics.selection();
                    widget.onTap(i);
                  },
                ),
              ],
            ],
          ),
        ],
      ),
      ),
    );
  }
}
