import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive_content_frame.dart';
import '../../../core/services/native/native_sync_coordinator.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../data/datasources/eid_and_qadr_catalog.dart';
import '../domain/entities/seasonal_entities.dart';
import '../presentation/cubit/eid_audio_cubit.dart';
import '../presentation/cubit/seasonal_cubit.dart';
import '../presentation/cubit/seasonal_state.dart';
import 'widgets/eid_takbeerat_card.dart';
import 'widgets/eid_takbeerat_player_bar.dart';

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
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'eid_screen_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: BlocBuilder<SeasonalCubit, SeasonalState>(
        builder: (context, state) {
          final isFitr = state.mode != SeasonalMode.eidAlAdha;
          final sunnahs = EidAndQadrCatalog.eidSunnahs(isAlFitr: isFitr);
          final cubit = context.read<SeasonalCubit>();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: ResponsiveContentFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: EdgeInsets.all(18.r),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      gradient: LinearGradient(
                        colors: [
                          appColors.emeraldBevelTop,
                          appColors.emeraldBevelBottom,
                        ],
                      ),
                      border: Border.all(
                        color: appColors.accentGold.withValues(alpha: 0.48),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          isFitr ? 'eid_fitr_title'.tr() : 'eid_adha_title'.tr(),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.quranPage,
                          ),
                        ),
                        Gap(4.h),
                        Text(
                          'eid_greeting_phrase'.tr(),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.accentLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap(14.h),
                  EidTakbeeratCard(
                    count: state.eidTakbeerCount,
                    onIncrement: cubit.incrementTakbeer,
                    onReset: cubit.resetTakbeer,
                    playerSlot: const EidTakbeeratPlayerBar(),
                  ),
                  Gap(16.h),
                  Text(
                    'eid_sunnahs_title'.tr(),
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                      color: appColors.textPrimary,
                    ),
                  ),
                  Gap(10.h),
                  ...sunnahs.map((item) {
                    final checked = state.checkedEidIds.contains(item.id);
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Material(
                        color: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          side: BorderSide(
                            color: checked
                                ? theme.colorScheme.primary
                                      .withValues(alpha: 0.45)
                                : appColors.cardBorder,
                            width: 0.85,
                          ),
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          onTap: () {
                            AppHaptics.selection();
                            cubit.toggleEidItem(item.id);
                          },
                          leading: Icon(
                            checked
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            color: checked
                                ? theme.colorScheme.primary
                                : appColors.textMuted,
                          ),
                          title: Text(
                            item.titleFor(lang),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: appColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  Gap(20.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
