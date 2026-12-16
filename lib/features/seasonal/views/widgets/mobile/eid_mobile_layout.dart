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

/// Compact Mobile layout (< 600 dp): stacked Eid banner, Takbeerat card & Sunnah checklist.
class EidMobileLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final List<SeasonalChecklistItem> sunnahs;
  final ResponsiveSpec spec;

  const EidMobileLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.sunnahs,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final isFitr = state.mode != SeasonalMode.eidAlAdha;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: spec.horizontalGutter,
        vertical: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EidHeroBanner(isFitr: isFitr),
          Gap(spec.sectionGap),
          EidTakbeeratCard(
            count: state.eidTakbeerCount,
            onIncrement: cubit.incrementTakbeer,
            onReset: cubit.resetTakbeer,
            playerSlot: const EidTakbeeratPlayerBar(),
          ),
          Gap(spec.sectionGap),
          EidSunnahChecklist(
            sunnahs: sunnahs,
            checkedIds: state.checkedEidIds,
            onToggle: cubit.toggleEidItem,
          ),
          const Gap(20),
        ],
      ),
    );
  }
}
