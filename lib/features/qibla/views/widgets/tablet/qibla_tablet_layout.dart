import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../domain/entities/qibla_data.dart';
import '../qibla_calibration_hint.dart';
import '../qibla_compass_dial.dart';
import '../qibla_info_card.dart';
import '../qibla_status_views.dart';

/// Tablet layout (600–1023 dp): stacked on sm tier, 2-column Astrolabe + HUD sanctuary on md..xxl.
class QiblaTabletLayout extends StatelessWidget {
  final QiblaData data;
  final ResponsiveSpec spec;

  const QiblaTabletLayout({
    super.key,
    required this.data,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final isNarrowTablet = spec.tier == ResponsiveSizeTier.sm;
    final dialSize = spec.tierValue(
      sm: 276.0,
      md: 268.0,
      lg: 290.0,
      xl: 304.0,
      xxl: 316.0,
    );

    if (isNarrowTablet) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter, vertical: 20),
        child: ResponsiveContentFrame(
          maxWidth: 520,
          child: Column(
            children: [
              const QiblaLocationBadge(),
              const Gap(18),
              QiblaCompassDial(data: data, dialSize: dialSize),
              const Gap(20),
              QiblaInfoCard(data: data),
              const Gap(14),
              QiblaCalibrationHint(hasCompass: data.hasCompass),
            ],
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter, vertical: 24),
        child: ResponsiveContentFrame(
          maxWidth: spec.contentMaxWidth,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const QiblaLocationBadge(),
                    const Gap(18),
                    QiblaCompassDial(data: data, dialSize: dialSize),
                  ],
                ),
              ),
              Gap(spec.sectionGap.clamp(18.0, 28.0)),
              Expanded(
                flex: 6,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    QiblaInfoCard(data: data),
                    const Gap(14),
                    QiblaCalibrationHint(hasCompass: data.hasCompass),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
