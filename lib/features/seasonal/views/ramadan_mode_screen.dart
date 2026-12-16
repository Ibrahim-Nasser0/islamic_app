import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_bottom_sheet.dart';
import '../../../core/widgets/custom_filter_dropdown.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/seasonal_cubit.dart';
import '../presentation/cubit/seasonal_state.dart';
import 'widgets/desktop/ramadan_desktop_layout.dart';
import 'widgets/mobile/ramadan_mobile_layout.dart';
import 'widgets/ramadan_audio_sheet.dart';
import 'widgets/tablet/ramadan_tablet_layout.dart';

/// Ramadan Imsakiya (30-day astronomical timetable) & Last 10 Nights devotions screen.
class RamadanModeScreen extends StatelessWidget {
  const RamadanModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SeasonalCubit>()..refresh(),
      child: const _RamadanModeView(),
    );
  }
}

class _RamadanModeView extends StatelessWidget {
  const _RamadanModeView();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'ramadan_screen_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          BlocBuilder<SeasonalCubit, SeasonalState>(
            buildWhen: (p, c) => p.imsakOffsetMinutes != c.imsakOffsetMinutes,
            builder: (context, state) {
              const opts = [5, 10, 15, 20];
              return CustomFilterDropdown<int>(
                selectedValue: state.imsakOffsetMinutes,
                items: opts
                    .map((m) => CustomFilterDropdownItem<int>(
                          value: m,
                          label: 'ramadan_imsak_min_opt'.tr(namedArgs: {'min': '$m'}),
                        ))
                    .toList(),
                onSelected: context.read<SeasonalCubit>().setImsakOffsetMinutes,
                trigger: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w.clamp(8.0, 14.0),
                    vertical: 6.h.clamp(5.0, 8.0),
                  ),
                  decoration: BoxDecoration(
                    color: appColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12.r.clamp(10.0, 14.0)),
                    border: Border.all(color: appColors.cardBorder, width: 0.8),
                  ),
                  child: Text(
                    'ramadan_imsak_chip'.tr(
                      namedArgs: {'min': '${state.imsakOffsetMinutes}'},
                    ),
                    style: TextStyle(
                      fontSize: 11.sp.clamp(10.0, 13.0),
                      fontWeight: FontWeight.w700,
                      color: appColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.notifications_active_outlined,
              color: appColors.accentGold,
            ),
            tooltip: 'ramadan_audio_sheet_title'.tr(),
            onPressed: () {
              AppHaptics.light();
              final cubit = context.read<SeasonalCubit>();
              showCustomBottomSheet(
                context: context,
                child: RamadanAudioSheet(
                  initialPrefs: cubit.loadAudioPrefs(),
                  onChanged: cubit.updateAudioPrefs,
                ),
              );
            },
          ),
          Gap(4.w.clamp(3.0, 8.0)),
        ],
      ),
      body: BlocBuilder<SeasonalCubit, SeasonalState>(
        buildWhen: (p, c) =>
            p.isLoading != c.isLoading ||
            p.imsakiyah != c.imsakiyah ||
            p.todayRamadanDay != c.todayRamadanDay ||
            p.ramadanTabIndex != c.ramadanTabIndex ||
            p.checkedQadrIds != c.checkedQadrIds ||
            p.resolution != c.resolution,
        builder: (context, state) {
          if (state.isLoading || state.imsakiyah.isEmpty) {
            return ResponsiveContentFrame(
              padding: EdgeInsets.all(16.r.clamp(12.0, 24.0)),
              child: const CustomSkeleton(height: 360),
            );
          }

          final cubit = context.read<SeasonalCubit>();
          final todayDay = state.todayRamadanDay ?? state.imsakiyah.first;

          return AdaptiveLayoutBuilder.tiered(
            mobile: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => RamadanMobileLayout(
                state: state,
                cubit: cubit,
                todayDay: todayDay,
                spec: spec,
              ),
            ),
            tablet: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => RamadanTabletLayout(
                state: state,
                cubit: cubit,
                todayDay: todayDay,
                spec: spec,
              ),
            ),
            desktop: AdaptiveTierSlot.all(
              (ctx, constraints, spec) => RamadanDesktopLayout(
                state: state,
                cubit: cubit,
                todayDay: todayDay,
                spec: spec,
              ),
            ),
          );
        },
      ),
    );
  }
}
