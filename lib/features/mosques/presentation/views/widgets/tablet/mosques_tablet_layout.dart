import 'package:flutter/material.dart';

import '../../../../../../core/responsive/responsive.dart';
import '../../../cubit/mosques_cubit.dart';
import '../../../cubit/mosques_state.dart';
import '../mosque_floating_deck.dart';
import '../mosque_radius_bar.dart';
import '../mosques_list_view.dart';
import '../mosques_map_view.dart';
import '../mosques_skeleton_view.dart';
import '../mosques_status_views.dart';

/// Tablet layout (600–1023 dp) with constrained floating map controls & 2-column list grid.
class MosquesTabletLayout extends StatelessWidget {
  final MosquesState state;
  final MosquesCubit cubit;
  final ResponsiveSpec spec;

  const MosquesTabletLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final columns = spec.tierValue(sm: 1, md: 2, lg: 2, xl: 2, xxl: 2);

    if (state.status == MosquesStatus.loading) {
      return ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        child: Column(
          children: [
            MosqueRadiusBar(
              selectedRadius: state.radiusInMeters,
              onRadiusChanged: cubit.changeRadius,
            ),
            const Expanded(child: MosquesSkeletonView()),
          ],
        ),
      );
    }

    if (state.status == MosquesStatus.error) {
      return ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        child: Column(
          children: [
            MosqueRadiusBar(
              selectedRadius: state.radiusInMeters,
              onRadiusChanged: cubit.changeRadius,
            ),
            Expanded(
              child: MosquesErrorView(
                errorMessage: state.errorMessage,
                onRetry: cubit.loadNearbyMosques,
              ),
            ),
          ],
        ),
      );
    }

    if (state.isMapView) {
      return Stack(
        children: [
          MosquesMapView(
            userLatitude: state.userLatitude,
            userLongitude: state.userLongitude,
            radiusInMeters: state.radiusInMeters,
            mosques: state.mosques,
            selectedMosque: state.selectedMosque,
            onMosqueSelected: cubit.selectMosque,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: MosqueRadiusBar(
                  floating: true,
                  selectedRadius: state.radiusInMeters,
                  onRadiusChanged: cubit.changeRadius,
                ),
              ),
            ),
          ),
          if (state.selectedMosque != null && state.mosques.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: MosqueFloatingDeck(
                    mosques: state.mosques,
                    selectedMosque: state.selectedMosque!,
                    onSelectMosque: cubit.selectMosque,
                    onDirections: cubit.launchDirections,
                    onClose: cubit.clearSelectedMosque,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return ResponsiveContentFrame(
      maxWidth: spec.contentMaxWidth,
      child: Column(
        children: [
          MosqueRadiusBar(
            selectedRadius: state.radiusInMeters,
            onRadiusChanged: cubit.changeRadius,
          ),
          Expanded(
            child: MosquesListView(
              allMosques: state.mosques,
              filteredMosques: state.filteredMosques,
              searchQuery: state.searchQuery,
              columns: columns,
              onSearchChanged: cubit.updateSearchQuery,
              onMosqueSelected: cubit.selectMosqueOnMap,
              onDirections: cubit.launchDirections,
              onRefresh: cubit.loadNearbyMosques,
              onExpandRadius: () => cubit.changeRadius(5000.0),
            ),
          ),
        ],
      ),
    );
  }
}
