import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import '../../utils/extensions.dart';

/// Octagonal double-diamond emblem crest mirroring the Celestial Sanctuary brand.
class OctagonalIconFrame extends StatelessWidget {
  final Widget child;
  final double size;
  final bool active;

  const OctagonalIconFrame({
    super.key,
    required this.child,
    this.size = 44,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final s = size.w.clamp(size * 0.85, size * 1.25);
    final inner = s * 0.82;
    final cornerOuter = s * 0.20;
    final cornerInner = s * 0.24;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: inner,
              height: inner,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cornerOuter),
                color: active
                    ? appColors.emeraldBevelTop.withValues(alpha: 0.16)
                    : appColors.surfaceSubtle,
                border: Border.all(
                  color: appColors.accentGold.withValues(
                    alpha: active ? 0.55 : 0.25,
                  ),
                  width: 0.9,
                ),
              ),
            ),
          ),
          Container(
            width: inner,
            height: inner,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(cornerInner),
              gradient: active
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        appColors.emeraldBevelTop,
                        appColors.emeraldBevelBottom,
                      ],
                    )
                  : null,
              color: active ? null : appColors.navCapsuleBg,
              border: Border.all(
                color: appColors.accentGold.withValues(
                  alpha: active ? 0.6 : 0.28,
                ),
                width: 0.9,
              ),
            ),
            child: Center(child: child),
          ),
        ],
      ),
    );
  }
}
