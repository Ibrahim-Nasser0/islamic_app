import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/qibla_data.dart';
import 'qibla_astrolabe_painter.dart';
import 'qibla_compass_needle.dart';

/// Astrolabe Qibla compass with shortest-arc angle unwrapping and cached dial paint.
class QiblaCompassDial extends StatefulWidget {
  final QiblaData data;

  const QiblaCompassDial({super.key, required this.data});

  @override
  State<QiblaCompassDial> createState() => _QiblaCompassDialState();
}

class _QiblaCompassDialState extends State<QiblaCompassDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late double _continuousDialRad;
  late double _continuousNeedleRad;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _continuousDialRad = -widget.data.deviceHeading * (math.pi / 180.0);
    _continuousNeedleRad = widget.data.offset * (math.pi / 180.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulseAnimation();
  }

  @override
  void didUpdateWidget(covariant QiblaCompassDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newDialTarget = -widget.data.deviceHeading * (math.pi / 180.0);
    final newNeedleTarget = widget.data.offset * (math.pi / 180.0);
    _continuousDialRad = _unwrapTarget(_continuousDialRad, newDialTarget);
    _continuousNeedleRad = _unwrapTarget(_continuousNeedleRad, newNeedleTarget);
    _syncPulseAnimation();
  }

  static double _unwrapTarget(double current, double target) {
    final diff = math.atan2(
      math.sin(target - current),
      math.cos(target - current),
    );
    return current + diff;
  }

  void _syncPulseAnimation() {
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (widget.data.isAligned && !disabled) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAligned = widget.data.isAligned;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final animDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    final semanticsLabel = 'qibla_compass_semantics'.tr(namedArgs: {
      'offset': widget.data.offset.abs().toStringAsFixed(0),
      'qibla': widget.data.qiblaDirection.toStringAsFixed(0),
    });

    final cachedDial = RepaintBoundary(
      child: CustomPaint(
        size: Size(290.w, 290.w),
        painter: QiblaAstrolabePainter(
          primaryColor: theme.colorScheme.primary,
          accentGold: appColors.accentGold,
          tickColor: appColors.textMuted,
          cardinalColor: theme.colorScheme.onSurface,
          isAligned: isAligned,
        ),
      ),
    );
    final cachedNeedle = RepaintBoundary(
      child: QiblaCompassNeedle(appColors: appColors, isAligned: isAligned),
    );

    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        width: 300.w,
        height: 300.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildAlignmentHalo(appColors, isAligned, disableAnimations),
            _buildAstrolabeRim(theme, appColors, isAligned),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _continuousDialRad),
              duration: animDuration,
              curve: Curves.easeOutCubic,
              child: cachedDial,
              builder: (_, a, c) => Transform.rotate(angle: a, child: c),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _continuousNeedleRad),
              duration: animDuration,
              curve: Curves.easeOutCubic,
              child: cachedNeedle,
              builder: (_, a, c) => Transform.rotate(angle: a, child: c),
            ),
            QiblaKaabaJewel(
              appColors: appColors,
              isAligned: isAligned,
              disableAnimations: disableAnimations,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlignmentHalo(
    AppThemeColors appColors,
    bool isAligned,
    bool disableAnimations,
  ) {
    if (disableAnimations || !isAligned) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (_, _) => Container(
        width: 294.w * _pulseAnimation.value,
        height: 294.w * _pulseAnimation.value,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: appColors.statusSuccess.withValues(alpha: 0.05),
          border: Border.all(
            color: appColors.statusSuccess.withValues(alpha: 0.32),
          ),
        ),
      ),
    );
  }

  Widget _buildAstrolabeRim(
    ThemeData theme,
    AppThemeColors appColors,
    bool isAligned,
  ) =>
      Container(
        width: 290.w,
        height: 290.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.surface,
          boxShadow: isAligned
              ? [
                  BoxShadow(
                    color: appColors.statusSuccess.withValues(alpha: 0.14),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : appColors.cardShadow,
        ),
      );
}
