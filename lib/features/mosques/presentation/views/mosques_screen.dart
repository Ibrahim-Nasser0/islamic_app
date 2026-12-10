import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animations/button_animation.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/mosques_cubit.dart';
import '../cubit/mosques_state.dart';
import 'widgets/mosque_floating_deck.dart';
import 'widgets/mosque_radius_bar.dart';
import 'widgets/mosques_app_bar.dart';
import 'widgets/mosques_list_view.dart';
import 'widgets/mosques_map_view.dart';
import 'widgets/mosques_skeleton_view.dart';

class MosquesScreen extends StatelessWidget {
  const MosquesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MosquesCubit>()..loadNearbyMosques(),
      child: const _MosquesScreenContent(),
    );
  }
}

class _MosquesScreenContent extends StatelessWidget {
  const _MosquesScreenContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final cubit = context.read<MosquesCubit>();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(118.h),
        child: BlocSelector<MosquesCubit, MosquesState, ({int count, bool isMapView})>(
          selector: (s) => (count: s.mosques.length, isMapView: s.isMapView),
          builder: (_, header) => MosquesAppBar(
            mosquesCount: header.count,
            isMapView: header.isMapView,
            onSelectMapView: (isMap) => cubit.setViewMode(isMapView: isMap),
            onRefresh: cubit.loadNearbyMosques,
          ),
        ),
      ),
      body: BlocBuilder<MosquesCubit, MosquesState>(
        buildWhen: (p, c) =>
            p.status != c.status ||
            p.isMapView != c.isMapView ||
            p.radiusInMeters != c.radiusInMeters ||
            p.mosques != c.mosques ||
            p.selectedMosque != c.selectedMosque ||
            p.searchQuery != c.searchQuery ||
            p.userLatitude != c.userLatitude ||
            p.userLongitude != c.userLongitude ||
            p.errorMessage != c.errorMessage,
        builder: (context, state) => _buildBody(context, state, cubit, theme, appColors),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MosquesState state,
    MosquesCubit cubit,
    ThemeData theme,
    AppThemeColors appColors,
  ) {
    if (state.status == MosquesStatus.loading) {
      return Column(
        children: [
          MosqueRadiusBar(selectedRadius: state.radiusInMeters, onRadiusChanged: cubit.changeRadius),
          const Expanded(child: MosquesSkeletonView()),
        ],
      );
    }

    if (state.status == MosquesStatus.error) {
      return Column(
        children: [
          MosqueRadiusBar(selectedRadius: state.radiusInMeters, onRadiusChanged: cubit.changeRadius),
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OctagonalIconFrame(
                      size: 62,
                      child: Icon(Icons.wifi_off_rounded, size: 26.sp, color: theme.colorScheme.error),
                    ),
                    Gap(14.h),
                    Text(
                      state.errorMessage ?? 'no_mosques_found'.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: appColors.textMuted, fontSize: 13.sp),
                    ),
                    Gap(18.h),
                    CustomButton(
                      text: 'retry'.tr(),
                      width: 150.w,
                      height: 44.h,
                      borderRadius: 12,
                      fontSize: 13.sp,
                      onPressed: () => cubit.loadNearbyMosques(),
                    ).buttonAnimation(),
                  ],
                ),
              ),
            ),
          ),
        ],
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
            child: MosqueRadiusBar(
              floating: true,
              selectedRadius: state.radiusInMeters,
              onRadiusChanged: cubit.changeRadius,
            ),
          ),
          if (state.selectedMosque != null && state.mosques.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: MosqueFloatingDeck(
                mosques: state.mosques,
                selectedMosque: state.selectedMosque!,
                onSelectMosque: cubit.selectMosque,
                onDirections: cubit.launchDirections,
                onClose: cubit.clearSelectedMosque,
              ),
            ),
        ],
      );
    }

    return Column(
      children: [
        MosqueRadiusBar(selectedRadius: state.radiusInMeters, onRadiusChanged: cubit.changeRadius),
        Expanded(
          child: MosquesListView(
            allMosques: state.mosques,
            filteredMosques: state.filteredMosques,
            searchQuery: state.searchQuery,
            onSearchChanged: cubit.updateSearchQuery,
            onMosqueSelected: cubit.selectMosqueOnMap,
            onDirections: cubit.launchDirections,
            onRefresh: cubit.loadNearbyMosques,
            onExpandRadius: () => cubit.changeRadius(5000.0),
          ),
        ),
      ],
    );
  }
}
