import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../domain/entities/qibla_data.dart';
import '../qibla_calibration_hint.dart';
import '../qibla_compass_dial.dart';
import '../qibla_info_card.dart';
import '../qibla_kaaba_map.dart';
import '../qibla_status_views.dart';

/// Widescreen Desktop layout (>= 1024 dp): Geodesic Kaaba Vector Map + Astrolabe HUD panel.
class QiblaDesktopLayout extends StatelessWidget {
  final QiblaData data;
  final ResponsiveSpec spec;

  const QiblaDesktopLayout({
    super.key,
    required this.data,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final outerPad = spec.horizontalGutter.clamp(18.0, 28.0);
    final mapFlex = spec.tierValue(sm: 56, md: 58, lg: 60, xl: 62, xxl: 64);
    final panelFlex = 100 - mapFlex;
    final dialSize = spec.tierValue(
      sm: 205.0,
      md: 222.0,
      lg: 242.0,
      xl: 256.0,
      xxl: 272.0,
    );

    return Padding(
      padding: EdgeInsets.all(outerPad),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: mapFlex,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
                boxShadow: appColors.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: QiblaKaabaMap(data: data),
              ),
            ),
          ),
          Gap(spec.sectionGap.clamp(16.0, 26.0)),
          Expanded(
            flex: panelFlex,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
                boxShadow: appColors.cardShadow,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(spec.cardPadding.clamp(16.0, 24.0)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const QiblaLocationBadge(),
                    const Gap(14),
                    QiblaCompassDial(data: data, dialSize: dialSize),
                    const Gap(16),
                    QiblaInfoCard(data: data),
                    const Gap(12),
                    QiblaCalibrationHint(hasCompass: data.hasCompass),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
