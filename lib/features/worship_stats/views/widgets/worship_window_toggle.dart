import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/custom_segmented_control.dart';
import '../../presentation/cubit/worship_stats_cubit.dart';
import '../../presentation/cubit/worship_stats_state.dart';

/// Shared Weekly (7d) / Monthly (30d) segmented picker bound to [WorshipStatsCubit].
class WorshipWindowToggle extends StatelessWidget {
  const WorshipWindowToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WorshipStatsCubit>();
    return BlocSelector<WorshipStatsCubit, WorshipStatsState, int>(
      selector: (s) => s.windowDays == 7 ? 0 : 1,
      builder: (_, selectedSegment) => CustomSegmentedControl(
        options: [
          'worship_window_weekly'.tr(),
          'worship_window_monthly'.tr(),
        ],
        selectedIndex: selectedSegment,
        onValueChanged: cubit.switchWindow,
      ),
    );
  }
}
