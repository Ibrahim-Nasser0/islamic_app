import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../domain/entities/qibla_data.dart';
import '../qibla_calibration_hint.dart';
import '../qibla_compass_dial.dart';
import '../qibla_info_card.dart';
import '../qibla_status_views.dart';

/// Compact Mobile layout (< 600 dp): centered vertical Astrolabe dial, steering HUD, and calibration hint.
class QiblaMobileLayout extends StatelessWidget {
  final QiblaData data;
  final ResponsiveSpec spec;

  const QiblaMobileLayout({
    super.key,
    required this.data,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final dialSize = spec.tierValue(
      sm: 248.0,
      md: 278.0,
      lg: 292.0,
      xl: 300.0,
      xxl: 308.0,
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: spec.horizontalGutter,
        vertical: 14.h,
      ),
      child: Column(
        children: [
          const QiblaLocationBadge(),
          Gap(16.h),
          QiblaCompassDial(data: data, dialSize: dialSize),
          Gap(20.h),
          QiblaInfoCard(data: data),
          Gap(14.h),
          QiblaCalibrationHint(hasCompass: data.hasCompass),
          Gap(16.h),
        ],
      ),
    );
  }
}
