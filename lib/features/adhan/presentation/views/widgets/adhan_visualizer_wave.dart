import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/adhan_atmosphere.dart';
import 'adhan_center_medallion.dart';

/// Animated sacred octagram medallion with concentric pulse rings and reduced-motion guard.
class AdhanVisualizerWave extends StatefulWidget {
  final bool isPlaying;

  const AdhanVisualizerWave({super.key, required this.isPlaying});

  @override
  State<AdhanVisualizerWave> createState() => _AdhanVisualizerWaveState();
}

class _AdhanVisualizerWaveState extends State<AdhanVisualizerWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant AdhanVisualizerWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (widget.isPlaying && !disabled) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    final staticMedallion = AdhanCenterMedallion(isPlaying: widget.isPlaying);

    if (disabled || !widget.isPlaying) {
      return SizedBox(
        width: 240.w,
        height: 240.w,
        child: Stack(
          alignment: Alignment.center,
          children: [_buildOctagramStar(1.0), staticMedallion],
        ),
      );
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: staticMedallion,
        builder: (context, child) {
          final pulse = 1.0 + (math.sin(_controller.value * 2 * math.pi) * 0.035);
          return SizedBox(
            width: 240.w,
            height: 240.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _buildPulseRing((_controller.value + 0.0) % 1.0),
                _buildPulseRing((_controller.value + 0.33) % 1.0),
                _buildPulseRing((_controller.value + 0.66) % 1.0),
                _buildOctagramStar(pulse),
                child!,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPulseRing(double progress) {
    final size = 120.w + (progress * 115.w);
    final opacity = ((1.0 - progress) * 0.28).clamp(0.0, 1.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AdhanAtmosphere.goldMuted.withValues(alpha: opacity),
          width: 1.2.w,
        ),
      ),
    );
  }

  Widget _buildOctagramStar(double scale) {
    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: 130.w,
        height: 130.w,
        child: Stack(
          alignment: Alignment.center,
          children: [_buildStarSquare(0), _buildStarSquare(math.pi / 4)],
        ),
      ),
    );
  }

  Widget _buildStarSquare(double rotation) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 108.w,
        height: 108.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.36),
            width: 1.4.w,
          ),
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
    );
  }
}
