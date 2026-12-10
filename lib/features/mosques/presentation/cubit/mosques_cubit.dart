import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/services/location_preference_service.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/mosque.dart';
import '../../domain/repositories/mosques_repository.dart';
import 'mosques_state.dart';

class MosquesCubit extends Cubit<MosquesState> {
  final MosquesRepository repository;
  final Future<SavedLocationRecord> Function() _loadLocation;

  MosquesCubit({
    required this.repository,
    Future<SavedLocationRecord> Function()? loadLocation,
  })  : _loadLocation = loadLocation ?? LocationPreferenceService.getActiveLocation,
        super(const MosquesState());

  void _safeEmit(MosquesState newState) {
    if (!isClosed) emit(newState);
  }

  Future<void> loadNearbyMosques({double? radius}) async {
    final activeRadius = radius ?? state.radiusInMeters;
    _safeEmit(state.copyWith(
      status: MosquesStatus.loading,
      radiusInMeters: activeRadius,
      errorMessage: () => null,
    ));

    try {
      final loc = await _loadLocation();
      final result = await repository.getNearbyMosques(
        latitude: loc.latitude,
        longitude: loc.longitude,
        radiusInMeters: activeRadius,
      );

      result.fold(
        (failure) => _safeEmit(state.copyWith(
          status: MosquesStatus.error,
          userLatitude: loc.latitude,
          userLongitude: loc.longitude,
          errorMessage: () => failure.message,
        )),
        (mosques) => _safeEmit(state.copyWith(
          status: MosquesStatus.loaded,
          mosques: mosques,
          selectedMosque: () => mosques.isNotEmpty ? mosques.first : null,
          userLatitude: loc.latitude,
          userLongitude: loc.longitude,
        )),
      );
    } catch (e, stackTrace) {
      debugPrint('[MosquesCubit] loadNearbyMosques failed: $e\n$stackTrace');
      _safeEmit(state.copyWith(
        status: MosquesStatus.error,
        errorMessage: () => e.toString(),
      ));
    }
  }

  void selectMosque(Mosque mosque) {
    AppHaptics.selection();
    _safeEmit(state.copyWith(selectedMosque: () => mosque));
  }

  void clearSelectedMosque() {
    AppHaptics.light();
    _safeEmit(state.copyWith(selectedMosque: () => null));
  }

  void selectMosqueOnMap(Mosque mosque) {
    AppHaptics.selection();
    _safeEmit(state.copyWith(selectedMosque: () => mosque, isMapView: true));
  }

  void changeRadius(double radiusInMeters) {
    AppHaptics.selection();
    loadNearbyMosques(radius: radiusInMeters);
  }

  void toggleViewMode() {
    AppHaptics.selection();
    _safeEmit(state.copyWith(isMapView: !state.isMapView));
  }

  void setViewMode({required bool isMapView}) {
    if (state.isMapView == isMapView) return;
    AppHaptics.selection();
    _safeEmit(state.copyWith(isMapView: isMapView));
  }

  void updateSearchQuery(String query) {
    _safeEmit(state.copyWith(searchQuery: query));
  }

  Future<bool> launchDirections(Mosque mosque) async {
    AppHaptics.medium();
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=${mosque.latitude},${mosque.longitude}';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
