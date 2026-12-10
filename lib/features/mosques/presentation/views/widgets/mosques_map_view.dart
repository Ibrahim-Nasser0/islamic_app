import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../domain/entities/mosque.dart';
import 'mosque_marker_widget.dart';

/// Full-bleed Sanctuary Map showing user beacon, visual search radius circle, & Mosque pins.
class MosquesMapView extends StatefulWidget {
  final double userLatitude;
  final double userLongitude;
  final double radiusInMeters;
  final List<Mosque> mosques;
  final Mosque? selectedMosque;
  final ValueChanged<Mosque> onMosqueSelected;

  const MosquesMapView({
    super.key,
    required this.userLatitude,
    required this.userLongitude,
    required this.radiusInMeters,
    required this.mosques,
    required this.selectedMosque,
    required this.onMosqueSelected,
  });

  @override
  State<MosquesMapView> createState() => _MosquesMapViewState();
}

class _MosquesMapViewState extends State<MosquesMapView> {
  final MapController _mapController = MapController();

  double _zoomForRadius(double meters) => switch (meters) {
        <= 600 => 15.6,
        <= 1200 => 14.8,
        <= 3200 => 13.6,
        _ => 12.8,
      };

  @override
  void didUpdateWidget(covariant MosquesMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedMosque != null &&
        widget.selectedMosque != oldWidget.selectedMosque) {
      _mapController.move(
        LatLng(widget.selectedMosque!.latitude, widget.selectedMosque!.longitude),
        15.4,
      );
    } else if ((widget.radiusInMeters - oldWidget.radiusInMeters).abs() > 1.0) {
      _mapController.move(
        LatLng(widget.userLatitude, widget.userLongitude),
        _zoomForRadius(widget.radiusInMeters),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final userPos = LatLng(widget.userLatitude, widget.userLongitude);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: userPos,
            initialZoom: _zoomForRadius(widget.radiusInMeters),
            minZoom: 10.0,
            maxZoom: 18.0,
          ),
          children: [
            TileLayer(
              urlTemplate: appColors.mapTileUrl,
              userAgentPackageName: 'com.zad.almuslim',
              maxZoom: 19,
              tileBuilder: (context, tileWidget, tile) {
                final filter = appColors.mapColorFilter;
                return filter != null
                    ? ColorFiltered(colorFilter: filter, child: tileWidget)
                    : tileWidget;
              },
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: userPos,
                  radius: widget.radiusInMeters,
                  useRadiusInMeter: true,
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderColor: theme.colorScheme.primary.withValues(alpha: 0.34),
                  borderStrokeWidth: 1.4,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: userPos,
                  width: 28.r,
                  height: 28.r,
                  child: Container(
                    padding: EdgeInsets.all(4.r),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.2),
                      ),
                    ),
                  ),
                ),
                ...widget.mosques.asMap().entries.map((entry) {
                  final m = entry.value;
                  return Marker(
                    point: LatLng(m.latitude, m.longitude),
                    width: 46.r,
                    height: 54.r,
                    child: MosqueMarkerWidget(
                      mosque: m,
                      isSelected: widget.selectedMosque?.id == m.id,
                      isNearest: entry.key == 0,
                      onTap: () => widget.onMosqueSelected(m),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
        PositionedDirectional(
          top: 70.h,
          end: 14.w,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: appColors.accentGold.withValues(alpha: 0.34), width: 0.9),
              boxShadow: appColors.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ctrlBtn(context, Icons.my_location_rounded, 'map_my_location_tooltip'.tr(), () {
                  AppHaptics.light();
                  _mapController.move(userPos, _zoomForRadius(widget.radiusInMeters));
                }),
                Container(width: 26.w, height: 0.8, color: appColors.cardBorder),
                _ctrlBtn(context, Icons.add_rounded, 'map_zoom_in_tooltip'.tr(), () {
                  AppHaptics.light();
                  _mapController.move(_mapController.camera.center, (_mapController.camera.zoom + 1).clamp(10.0, 18.0));
                }),
                Container(width: 26.w, height: 0.8, color: appColors.cardBorder),
                _ctrlBtn(context, Icons.remove_rounded, 'map_zoom_out_tooltip'.tr(), () {
                  AppHaptics.light();
                  _mapController.move(_mapController.camera.center, (_mapController.camera.zoom - 1).clamp(10.0, 18.0));
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _ctrlBtn(BuildContext context, IconData icon, String tooltip, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14.r),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20.sp.clamp(18.0, 23.0), color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}
