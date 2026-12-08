import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive_content_frame.dart';
import '../../../core/services/notification/audio_reminders_scheduler.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_bottom_sheet.dart';
import '../../../core/widgets/custom_filter_dropdown.dart';
import '../../../core/widgets/custom_segmented_control.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../../settings/data/datasources/settings_audio_store.dart';
import '../../settings/domain/entities/audio_reminder_prefs.dart';
import '../presentation/cubit/seasonal_cubit.dart';
import '../presentation/cubit/seasonal_state.dart';
import 'widgets/ramadan_audio_sheet.dart';
import 'widgets/ramadan_day_hero_card.dart';
import 'widgets/ramadan_imsakiyah_table.dart';
import 'widgets/ramadan_last_ten_tab.dart';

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
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: appColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: appColors.cardBorder, width: 0.8),
                  ),
                  child: Text(
                    'ramadan_imsak_chip'.tr(
                      namedArgs: {'min': '${state.imsakOffsetMinutes}'},
                    ),
                    style: TextStyle(
                      fontSize: 11.sp,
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
              final store = sl.isRegistered<SettingsAudioStore>()
                  ? sl<SettingsAudioStore>()
                  : null;
              showCustomBottomSheet(
                context: context,
                child: RamadanAudioSheet(
                  initialPrefs: store?.load() ?? const AudioReminderPrefs(),
                  onChanged: (next) async {
                    await store?.save(next);
                    if (sl.isRegistered<AudioRemindersScheduler>()) {
                      await sl<AudioRemindersScheduler>().syncSeasonalAudio(
                        prefs: next,
                      );
                    }
                  },
                ),
              );
            },
          ),
          Gap(4.w),
        ],
      ),
      body: BlocBuilder<SeasonalCubit, SeasonalState>(
        builder: (context, state) {
          if (state.isLoading || state.imsakiyah.isEmpty) {
            return Padding(
              padding: EdgeInsets.all(16.r),
              child: const CustomSkeleton(height: 360),
            );
          }

          final cubit = context.read<SeasonalCubit>();
          final todayDay = state.todayRamadanDay ?? state.imsakiyah.first;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: ResponsiveContentFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamadanDayHeroCard(
                    hijriYear: state.resolution.hijriYear,
                    day: todayDay,
                  ),
                  Gap(14.h),
                  CustomSegmentedControl(
                    options: [
                      'ramadan_tab_imsakiyah'.tr(),
                      'ramadan_tab_last_ten'.tr(),
                    ],
                    selectedIndex: state.ramadanTabIndex,
                    onValueChanged: cubit.selectRamadanTab,
                  ),
                  Gap(14.h),
                  if (state.ramadanTabIndex == 0)
                    RamadanImsakiyahTable(
                      days: state.imsakiyah,
                      activeRamadanDay: todayDay.ramadanDay,
                    )
                  else
                    RamadanLastTenTab(
                      checkedIds: state.checkedQadrIds,
                      onToggleItem: cubit.toggleQadrItem,
                    ),
                  Gap(24.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
