import 'package:equatable/equatable.dart';
import '../../domain/entities/mosque.dart';

enum MosquesStatus { initial, loading, loaded, error }

class MosquesState extends Equatable {
  final MosquesStatus status;
  final List<Mosque> mosques;
  final Mosque? selectedMosque;
  final double userLatitude;
  final double userLongitude;
  final double radiusInMeters;
  final bool isMapView;
  final String searchQuery;
  final String? errorMessage;

  const MosquesState({
    this.status = MosquesStatus.initial,
    this.mosques = const [],
    this.selectedMosque,
    this.userLatitude = 30.0444,
    this.userLongitude = 31.2357,
    this.radiusInMeters = 3000.0,
    this.isMapView = true,
    this.searchQuery = '',
    this.errorMessage,
  });

  List<Mosque> get filteredMosques {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return mosques;
    return mosques.where((m) {
      final name = m.name.toLowerCase();
      final street = (m.street ?? '').toLowerCase();
      return name.contains(q) || street.contains(q);
    }).toList();
  }

  MosquesState copyWith({
    MosquesStatus? status,
    List<Mosque>? mosques,
    Mosque? Function()? selectedMosque,
    double? userLatitude,
    double? userLongitude,
    double? radiusInMeters,
    bool? isMapView,
    String? searchQuery,
    String? Function()? errorMessage,
  }) {
    return MosquesState(
      status: status ?? this.status,
      mosques: mosques ?? this.mosques,
      selectedMosque:
          selectedMosque != null ? selectedMosque() : this.selectedMosque,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      radiusInMeters: radiusInMeters ?? this.radiusInMeters,
      isMapView: isMapView ?? this.isMapView,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        mosques,
        selectedMosque,
        userLatitude,
        userLongitude,
        radiusInMeters,
        isMapView,
        searchQuery,
        errorMessage,
      ];
}
