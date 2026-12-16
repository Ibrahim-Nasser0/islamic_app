import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../domain/entities/seasonal_entities.dart';
import '../../../presentation/cubit/seasonal_cubit.dart';
import '../../../presentation/cubit/seasonal_state.dart';
import '../eid_hero_banner.dart';
import '../eid_sunnah_checklist.dart';
import '../eid_takbeerat_card.dart';
import '../eid_takbeerat_player_bar.dart';

/// Tablet layout (600–1023 dp): constrained column on sm, 2-column Takbeerat + Sunnah split on md..xxl.
class EidTabletLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final List<SeasonalChecklistItem> sunnahs;
  final ResponsiveSpec spec;

  const EidTabletLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.sunnahs,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final isFitr = state.mode != SeasonalMode.eidAlAdha;
    final isSplit = spec.tier != ResponsiveSizeTier.sm;

    final takbeeratCard = EidTakbeeratCard(
      count: state.eidTakbeerCount,
      onIncrement: cubit.incrementTakbeer,
      onReset: cubit.resetTakbeer,
      playerSlot: const EidTakbeeratPlayerBar(),
    );
    final checklist = EidSunnahChecklist(
      sunnahs: sunnahs,
      checkedIds: state.checkedEidIds,
      onToggle: cubit.toggleEidItem,
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EidHeroBanner(isFitr: isFitr),
            Gap(spec.sectionGap),
            if (isSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: takbeeratCard),
                  Gap(spec.sectionGap.clamp(16.0, 24.0)),
                  Expanded(flex: 5, child: checklist),
                ],
              )
            else ...[
              takbeeratCard,
              Gap(spec.sectionGap),
              checklist,
            ],
          ],
        ),
      ),
    );
  }
}
