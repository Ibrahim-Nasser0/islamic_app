import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../presentation/cubit/hijri_calendar_state.dart';
import '../hijri_calendar_grid_card.dart';
import '../selected_day_prayers_panel.dart';

/// Compact Mobile layout (< 600 dp): vertical stack of calendar grid card and selected day panel.
class HijriMobileLayout extends StatelessWidget {
  final HijriCalendarState state;
  final ResponsiveSpec spec;

  const HijriMobileLayout({
    super.key,
    required this.state,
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
          HijriCalendarGridCard(state: state),
          Gap(spec.sectionGap),
          SelectedDayPrayersPanel(
            day: state.selectedDay!,
            schedule: state.selectedSchedule,
          ),
        ],
      ),
    );
  }
}
