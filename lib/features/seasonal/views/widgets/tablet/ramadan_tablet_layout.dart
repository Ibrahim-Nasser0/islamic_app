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

/// Tablet layout (600–1023 dp): constrained segmented flow on sm–lg, simultaneous 2-col on xl–xxl.
class RamadanTabletLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final RamadanImsakiyahDay todayDay;
  final ResponsiveSpec spec;

  const RamadanTabletLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.todayDay,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final showSimultaneous = spec.tier == ResponsiveSizeTier.xl ||
        spec.tier == ResponsiveSizeTier.xxl;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter),
        child: showSimultaneous
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: RamadanImsakiyahTable(
                      days: state.imsakiyah,
                      activeRamadanDay: todayDay.ramadanDay,
                    ),
                  ),
                  Gap(spec.sectionGap.clamp(16.0, 24.0)),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RamadanDayHeroCard(
                          hijriYear: state.resolution.hijriYear,
                          day: todayDay,
                        ),
                        Gap(spec.sectionGap),
                        RamadanLastTenTab(
                          checkedIds: state.checkedQadrIds,
                          onToggleItem: cubit.toggleQadrItem,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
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
                ],
              ),
      ),
    );
  }
}
