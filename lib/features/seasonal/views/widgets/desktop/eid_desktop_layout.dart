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

/// Widescreen Desktop layout (>= 1024 dp): Banner & Takbeerat player beside Eid Sunnah checklist.
class EidDesktopLayout extends StatelessWidget {
  final SeasonalState state;
  final SeasonalCubit cubit;
  final List<SeasonalChecklistItem> sunnahs;
  final ResponsiveSpec spec;

  const EidDesktopLayout({
    super.key,
    required this.state,
    required this.cubit,
    required this.sunnahs,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final isFitr = state.mode != SeasonalMode.eidAlAdha;
    final leftFlex = spec.tierValue(sm: 6, md: 6, lg: 7, xl: 7, xxl: 7);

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
              flex: leftFlex,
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
                ],
              ),
            ),
            Gap(spec.sectionGap.clamp(18.0, 28.0)),
            Expanded(
              flex: 5,
              child: EidSunnahChecklist(
                sunnahs: sunnahs,
                checkedIds: state.checkedEidIds,
                onToggle: cubit.toggleEidItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
