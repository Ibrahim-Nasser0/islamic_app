import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../presentation/cubit/hijri_calendar_state.dart';
import '../hijri_calendar_grid_card.dart';
import '../selected_day_prayers_panel.dart';

/// Widescreen Desktop layout (>= 1024 dp): side-by-side calendar grid & daily prayer times inspector.
class HijriDesktopLayout extends StatelessWidget {
  final HijriCalendarState state;
  final ResponsiveSpec spec;

  const HijriDesktopLayout({
    super.key,
    required this.state,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final calendarFlex = spec.tierValue(sm: 6, md: 6, lg: 7, xl: 7, xxl: 7);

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
              flex: calendarFlex,
              child: HijriCalendarGridCard(state: state),
            ),
            Gap(spec.sectionGap.clamp(18.0, 28.0)),
            Expanded(
              flex: 5,
              child: SelectedDayPrayersPanel(
                day: state.selectedDay!,
                schedule: state.selectedSchedule,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
