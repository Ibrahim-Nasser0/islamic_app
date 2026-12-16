import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gap/gap.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/qibla_data.dart';

/// Interactive geodesic map connecting the user's city directly to the Holy Kaaba (21.4225°N, 39.8262°E).
class QiblaKaabaMap extends StatelessWidget {
  final QiblaData data;

  const QiblaKaabaMap({super.key, required this.data});

  static const LatLng _kaaba = LatLng(21.4225, 39.8262);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;
    final userPos = LatLng(data.latitude, data.longitude);
    final arcPoints = _greatCircleArc(userPos, _kaaba, steps: 28);
    final midpoint = arcPoints[arcPoints.length ~/ 2];
    final cityLabel = data.localizedLocation(lang).isNotEmpty
        ? data.localizedLocation(lang)
        : 'cairo_egypt'.tr();
    final distanceText = 'km_unit'.tr(
      namedArgs: {'count': data.distanceKm.toStringAsFixed(0)},
    );
    final angleText = '${data.qiblaDirection.toStringAsFixed(1)}°';

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: midpoint,
            initialZoom: _zoomForDistance(data.distanceKm),
            minZoom: 2.0,
            maxZoom: 14.0,
          ),
          children: [
            TileLayer(
              urlTemplate: appColors.mapTileUrl,
              userAgentPackageName: 'com.ibrahimnasser.noorak',
              maxZoom: 18,
              tileBuilder: (_, tileWidget, _) {
                final filter = appColors.mapColorFilter;
                return filter != null
                    ? ColorFiltered(colorFilter: filter, child: tileWidget)
                    : tileWidget;
              },
            ),
            PolylineLayer(
              polylines: [
                Polyline(points: arcPoints, strokeWidth: 4.5, color: appColors.accentGold.withValues(alpha: 0.24)),
                Polyline(points: arcPoints, strokeWidth: 2.2, color: appColors.accentGold),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: userPos,
                  width: 40,
                  height: 40,
                  child: _beaconDot(context, theme.colorScheme.primary, Icons.my_location_rounded, AppColors.quranPage),
                ),
                Marker(
                  point: _kaaba,
                  width: 44,
                  height: 44,
                  child: _beaconDot(context, appColors.emeraldBevelTop, FlutterIslamicIcons.solidKaaba, AppColors.accentLight),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 14,
          left: 14,
          right: 14,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
                boxShadow: appColors.cardShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FlutterIslamicIcons.solidKaaba, size: 16, color: appColors.accentGold),
                  const Gap(8),
                  Flexible(
                    child: Text(
                      '$cityLabel  •  ${'makkah_almukarramah'.tr()}  ($angleText • $distanceText)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _beaconDot(BuildContext context, Color bg, IconData icon, Color iconColor) {
    final appColors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        border: Border.all(color: appColors.accentGold, width: 1.6),
        boxShadow: appColors.cardShadow,
      ),
      child: Icon(icon, size: 18, color: iconColor),
    );
  }

  static double _zoomForDistance(double km) {
    if (km < 250) return 7.4;
    if (km < 800) return 5.8;
    if (km < 2200) return 4.6;
    if (km < 5500) return 3.6;
    return 2.6;
  }

  static List<LatLng> _greatCircleArc(LatLng start, LatLng end, {required int steps}) {
    final lat1 = start.latitudeInRad;
    final lon1 = start.longitudeInRad;
    final lat2 = end.latitudeInRad;
    final lon2 = end.longitudeInRad;
    final d = 2 * math.asin(math.sqrt(
      math.pow(math.sin((lat2 - lat1) / 2), 2) +
          math.cos(lat1) * math.cos(lat2) * math.pow(math.sin((lon2 - lon1) / 2), 2),
    ));
    if (d < 1e-6) return [start, end];

    return [
      for (int i = 0; i <= steps; i++)
        () {
          final f = i / steps;
          final a = math.sin((1 - f) * d) / math.sin(d);
          final b = math.sin(f * d) / math.sin(d);
          final x = a * math.cos(lat1) * math.cos(lon1) + b * math.cos(lat2) * math.cos(lon2);
          final y = a * math.cos(lat1) * math.sin(lon1) + b * math.cos(lat2) * math.sin(lon2);
          final z = a * math.sin(lat1) + b * math.sin(lat2);
          return LatLng(
            math.atan2(z, math.sqrt(x * x + y * y)) * 180.0 / math.pi,
            math.atan2(y, x) * 180.0 / math.pi,
          );
        }(),
    ];
  }
}
