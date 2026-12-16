import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../domain/entities/seasonal_entities.dart';
import '../../../presentation/cubit/seasonal_cubit.dart';
import '../../../presentation/cubit/seasonal_state.dart';
import '../ramadan_day_hero_card.dart';
import '../ramadan_imsakiyah_table.dart';
import '../ramadan_last_ten_tab.dart';

/// Widescreen Desktop layout (>= 1024 dp): simultaneous 30-day Imsakiya beside Hero & Last 10 Nights.
class RamadanDesktopLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final RamadanImsakiyahDay todayDay;
  final ResponsiveSpec spec;

  const RamadanDesktopLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.todayDay,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final tableFlex = spec.tierValue(sm: 6, md: 6, lg: 7, xl: 7, xxl: 7);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: tableFlex,
              child: RamadanImsakiyahTable(
                days: state.imsakiyah,
                activeRamadanDay: todayDay.ramadanDay,
              ),
            ),
            Gap(spec.sectionGap.clamp(18.0, 28.0)),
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
        ),
      ),
    );
  }
}
