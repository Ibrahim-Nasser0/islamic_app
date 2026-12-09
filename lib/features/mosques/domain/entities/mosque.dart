import 'package:equatable/equatable.dart';

/// Mosque Domain Entity
class Mosque extends Equatable {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distanceInMeters;
  final String? street;

  const Mosque({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distanceInMeters,
    this.street,
  });

  /// Unit-agnostic distance breakdown `(isMeters, formattedNumber)`.
  ({bool isMeters, String value}) get distanceBreakdown {
    if (distanceInMeters < 1000) {
      return (isMeters: true, value: '${distanceInMeters.round()}');
    }
    return (isMeters: false, value: (distanceInMeters / 1000).toStringAsFixed(1));
  }

  /// Legacy formatted distance string (use [distanceBreakdown] in localized UI).
  String get formattedDistance {
    final b = distanceBreakdown;
    return b.isMeters ? '${b.value} م' : '${b.value} كم';
  }

  /// Approximate walking minutes (average 80 meters per minute)
  int get walkingMinutes {
    final mins = (distanceInMeters / 80).round();
    return mins < 1 ? 1 : mins;
  }

  /// Approximate driving minutes (average 350 meters per minute in city)
  int get drivingMinutes {
    final mins = (distanceInMeters / 350).round();
    return mins < 1 ? 1 : mins;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        latitude,
        longitude,
        distanceInMeters,
        street,
      ];
}
