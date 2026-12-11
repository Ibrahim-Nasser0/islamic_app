import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive.dart';
import '../cubit/mosques_cubit.dart';
import '../cubit/mosques_state.dart';
import 'widgets/desktop/mosques_desktop_layout.dart';
import 'widgets/mobile/mosques_mobile_layout.dart';
import 'widgets/mosques_app_bar.dart';
import 'widgets/tablet/mosques_tablet_layout.dart';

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
    final cubit = context.read<MosquesCubit>();
    final showViewToggle = context.windowSize != WindowSizeClass.expanded;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          showViewToggle ? 118.h.clamp(114.0, 164.0) : 76.h.clamp(70.0, 92.0),
        ),
        child: BlocSelector<MosquesCubit, MosquesState,
            ({int count, bool isMapView})>(
          key: ValueKey<bool>(showViewToggle),
          selector: (s) => (count: s.mosques.length, isMapView: s.isMapView),
          builder: (_, header) => MosquesAppBar(
            mosquesCount: header.count,
            isMapView: header.isMapView,
            showViewToggle: showViewToggle,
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
        builder: (context, state) => AdaptiveLayoutBuilder.tiered(
          mobile: AdaptiveTierSlot.all(
            (ctx, constraints, spec) =>
                MosquesMobileLayout(state: state, cubit: cubit, spec: spec),
          ),
          tablet: AdaptiveTierSlot.all(
            (ctx, constraints, spec) =>
                MosquesTabletLayout(state: state, cubit: cubit, spec: spec),
          ),
          desktop: AdaptiveTierSlot.all(
            (ctx, constraints, spec) =>
                MosquesDesktopLayout(state: state, cubit: cubit, spec: spec),
          ),
        ),
      ),
    );
  }
}
