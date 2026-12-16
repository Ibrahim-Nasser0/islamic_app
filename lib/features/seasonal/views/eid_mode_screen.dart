import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../notifications/data/sync/native_sync_coordinator.dart';
import '../data/datasources/eid_and_qadr_catalog.dart';
import '../domain/entities/seasonal_entities.dart';
import '../presentation/cubit/eid_audio_cubit.dart';
import '../presentation/cubit/seasonal_cubit.dart';
import '../presentation/cubit/seasonal_state.dart';
import 'widgets/desktop/eid_desktop_layout.dart';
import 'widgets/mobile/eid_mobile_layout.dart';
import 'widgets/tablet/eid_tablet_layout.dart';

/// Eid celebration screen displaying audio & written Takbeerat counter and Eid Sunnah checklist.
class EidModeScreen extends StatefulWidget {
  const EidModeScreen({super.key});

  @override
  State<EidModeScreen> createState() => _EidModeScreenState();
}

class _EidModeScreenState extends State<EidModeScreen> {
  late final EidAudioCubit _audioCubit;

  @override
  void initState() {
    super.initState();
    _audioCubit =
        sl.isRegistered<EidAudioCubit>() ? sl<EidAudioCubit>() : EidAudioCubit();
    if (sl.isRegistered<NativeSyncCoordinator>()) {
      sl<NativeSyncCoordinator>().setAdhanStartedHandler(
        _audioCubit.stopExternal,
      );
    }
  }

  @override
  void dispose() {
    if (sl.isRegistered<NativeSyncCoordinator>()) {
      sl<NativeSyncCoordinator>().setAdhanStartedHandler(null);
    }
    _audioCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SeasonalCubit>()..refresh()),
        BlocProvider.value(value: _audioCubit),
      ],
      child: const _EidModeView(),
    );
  }
}

class _EidModeView extends StatelessWidget {
  const _EidModeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'eid_screen_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: BlocBuilder<SeasonalCubit, SeasonalState>(
        buildWhen: (p, c) =>
            p.mode != c.mode ||
            p.eidTakbeerCount != c.eidTakbeerCount ||
            p.checkedEidIds != c.checkedEidIds,
        builder: (context, state) {
          final isFitr = state.mode != SeasonalMode.eidAlAdha;
          final sunnahs = EidAndQadrCatalog.eidSunnahs(isAlFitr: isFitr);
          final cubit = context.read<SeasonalCubit>();

          return AdaptiveLayoutBuilder.tiered(
            mobile: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => EidMobileLayout(
                state: state,
                cubit: cubit,
                sunnahs: sunnahs,
                spec: spec,
              ),
            ),
            tablet: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => EidTabletLayout(
                state: state,
                cubit: cubit,
                sunnahs: sunnahs,
                spec: spec,
              ),
            ),
            desktop: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => EidDesktopLayout(
                state: state,
                cubit: cubit,
                sunnahs: sunnahs,
                spec: spec,
              ),
            ),
          );
        },
      ),
    );
  }
}
