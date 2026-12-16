import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../domain/entities/seasonal_entities.dart';
import '../../../presentation/cubit/seasonal_cubit.dart';
import '../../../presentation/cubit/seasonal_state.dart';
import '../ramadan_day_hero_card.dart';
import '../ramadan_imsakiyah_table.dart';
import '../ramadan_last_ten_tab.dart';

/// Compact Mobile layout (< 600 dp): today's hero card + segmented Imsakiya/Last 10 Nights switcher.
class RamadanMobileLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final RamadanImsakiyahDay todayDay;
  final ResponsiveSpec spec;

  const RamadanMobileLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.todayDay,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: spec.horizontalGutter,
        vertical: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RamadanDayHeroCard(
            hijriYear: state.resolution.hijriYear,
            day: todayDay,
          ),
          Gap(spec.sectionGap),
          CustomSegmentedControl(
            options: [
              'ramadan_tab_imsakiyah'.tr(),
              'ramadan_tab_last_ten'.tr(),
            ],
            selectedIndex: state.ramadanTabIndex,
            onValueChanged: cubit.selectRamadanTab,
          ),
          Gap(spec.sectionGap),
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
          const Gap(24),
        ],
      ),
    );
  }
}
