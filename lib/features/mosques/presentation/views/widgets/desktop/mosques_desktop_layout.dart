import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/responsive/responsive.dart';
import '../../../../../../core/utils/extensions.dart';
import '../../../../../../core/widgets/custom_skeleton.dart';
import '../../../cubit/mosques_cubit.dart';
import '../../../cubit/mosques_state.dart';
import '../mosque_floating_deck.dart';
import '../mosque_radius_bar.dart';
import '../mosques_list_view.dart';
import '../mosques_map_view.dart';
import '../mosques_skeleton_view.dart';
import '../mosques_status_views.dart';

/// Widescreen Desktop layout (>= 1024 dp): simultaneous 60/40 Map + Radius/List split view.
class MosquesDesktopLayout extends StatelessWidget {
  final MosquesState state;
  final MosquesCubit cubit;
  final ResponsiveSpec spec;

  const MosquesDesktopLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final outerPad = spec.horizontalGutter.clamp(16.0, 28.0);
    final mapFlex = spec.tierValue(sm: 58, md: 60, lg: 62, xl: 64, xxl: 65);
    final listFlex = 100 - mapFlex;

    if (state.status == MosquesStatus.error) {
      return Center(
        child: MosquesErrorView(
          errorMessage: state.errorMessage,
          onRetry: cubit.loadNearbyMosques,
        ),
      );
    }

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
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
                boxShadow: appColors.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: state.status == MosquesStatus.loading
                    ? const CustomSkeleton(
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: 19,
                      )
                    : Stack(
                        children: [
                          MosquesMapView(
                            userLatitude: state.userLatitude,
                            userLongitude: state.userLongitude,
                            radiusInMeters: state.radiusInMeters,
                            mosques: state.mosques,
                            selectedMosque: state.selectedMosque,
                            onMosqueSelected: cubit.selectMosque,
                          ),
                          if (state.selectedMosque != null &&
                              state.mosques.isNotEmpty)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 560),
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
                      ),
              ),
            ),
          ),
          Gap(spec.sectionGap.clamp(16.0, 24.0)),
          Expanded(
            flex: listFlex,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
                boxShadow: appColors.cardShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Column(
                  children: [
                    MosqueRadiusBar(
                      selectedRadius: state.radiusInMeters,
                      onRadiusChanged: cubit.changeRadius,
                    ),
                    Expanded(
                      child: state.status == MosquesStatus.loading
                          ? const MosquesSkeletonView()
                          : MosquesListView(
                              allMosques: state.mosques,
                              filteredMosques: state.filteredMosques,
                              searchQuery: state.searchQuery,
                              columns: 1,
                              onSearchChanged: cubit.updateSearchQuery,
                              onMosqueSelected: cubit.selectMosque,
                              onDirections: cubit.launchDirections,
                              onRefresh: cubit.loadNearbyMosques,
                              onExpandRadius: () => cubit.changeRadius(5000.0),
                            ),
                    ),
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
