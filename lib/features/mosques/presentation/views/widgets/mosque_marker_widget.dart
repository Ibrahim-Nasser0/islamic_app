import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../domain/entities/mosque.dart';

/// Refined Celestial Sanctuary map pin highlighting Selected and Nearest (#1) mosques.
class MosqueMarkerWidget extends StatelessWidget {
  final Mosque mosque;
  final bool isSelected;
  final bool isNearest;
  final VoidCallback onTap;

  const MosqueMarkerWidget({
    super.key,
    required this.mosque,
    required this.isSelected,
    this.isNearest = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final displayName =
        mosque.name.isNotEmpty ? mosque.name : 'mosque_default_name'.tr();
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final Color pinFill = isSelected
        ? appColors.emeraldBevelBottom
        : theme.colorScheme.surface;
    final Color borderColor = isSelected || isNearest
        ? appColors.accentGold
        : appColors.cardBorder;
    final Color iconColor = isSelected
        ? AppColors.accentLight
        : (isNearest ? appColors.accentGold : theme.colorScheme.primary);

    return Semantics(
      button: true,
      selected: isSelected,
      label: displayName,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: isSelected ? 1.18 : 1.0,
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(isSelected ? 7.r : 5.5.r),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
                        )
                      : null,
                  color: isSelected ? null : pinFill,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor,
                    width: isSelected ? 1.8 : (isNearest ? 1.4 : 1.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isSelected ? 0.22 : 0.12),
                      blurRadius: isSelected ? 8 : 4,
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                child: Icon(
                  FlutterIslamicIcons.locationMosque,
                  size: isSelected ? 17.sp : 14.sp,
                  color: iconColor,
                ),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  size: Size(8.w, 5.h),
                  painter: _MarkerArrowPainter(
                    color: isSelected ? appColors.emeraldBevelBottom : borderColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkerArrowPainter extends CustomPainter {
  final Color color;
  const _MarkerArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MarkerArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
