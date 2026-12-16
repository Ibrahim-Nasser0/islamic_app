import 'package:equatable/equatable.dart';

/// Immutable domain model representing Qibla direction, device heading and alignment.
class QiblaData extends Equatable {
  final double qiblaDirection;
  final double deviceHeading;
  final double distanceKm;
  final double latitude;
  final double longitude;
  final String locationName;
  final String locationNameEn;
  final bool hasCompass;

  const QiblaData({
    required this.qiblaDirection,
    required this.deviceHeading,
    required this.distanceKm,
    this.latitude = 30.0444,
    this.longitude = 31.2357,
    required this.locationName,
    this.locationNameEn = '',
    this.hasCompass = true,
  });

  /// Returns localized city name respecting UI language code.
  String localizedLocation(String languageCode) {
    if (languageCode != 'ar' && locationNameEn.isNotEmpty) {
      return locationNameEn;
    }
    return locationName;
  }

  /// Offset in degrees between device top and the Kaaba direction.
  /// 0 means the device is pointing directly towards the Kaaba.
  double get offset {
    double diff = (qiblaDirection - deviceHeading) % 360;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }

  /// Whether the device is accurately aligned within +/- 3 degrees.
  bool get isAligned => offset.abs() <= 3.0;

  @override
  List<Object?> get props => [
        qiblaDirection,
        deviceHeading,
        distanceKm,
        latitude,
        longitude,
        locationName,
        locationNameEn,
        hasCompass,
      ];
}
