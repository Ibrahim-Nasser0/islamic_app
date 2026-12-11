import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../presentation/cubit/hijri_calendar_state.dart';
import '../hijri_calendar_grid_card.dart';
import '../selected_day_prayers_panel.dart';

/// Tablet layout (600–1023 dp): stacked on sm tier, balanced 6:5 side-by-side split on md..xxl.
class HijriTabletLayout extends StatelessWidget {
  final HijriCalendarState state;
  final ResponsiveSpec spec;

  const HijriTabletLayout({
    super.key,
    required this.state,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final isSplit = spec.tier != ResponsiveSizeTier.sm;
    final calendarCard = HijriCalendarGridCard(state: state);
    final prayersPanel = SelectedDayPrayersPanel(
      day: state.selectedDay!,
      schedule: state.selectedSchedule,
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 16),
      child: ResponsiveContentFrame(
        maxWidth: spec.contentMaxWidth,
        padding: EdgeInsets.symmetric(horizontal: spec.horizontalGutter),
        child: isSplit
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: calendarCard),
                  Gap(spec.sectionGap.clamp(14.0, 22.0)),
                  Expanded(flex: 5, child: prayersPanel),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  calendarCard,
                  Gap(spec.sectionGap),
                  prayersPanel,
                ],
              ),
      ),
    );
  }
}
