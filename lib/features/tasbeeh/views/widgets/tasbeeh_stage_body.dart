import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/widgets/custom_segmented_control.dart';
import '../../presentation/cubit/tasbeeh_cubit.dart';
import '../../presentation/cubit/tasbeeh_state.dart';
import 'tasbeeh_free_stage.dart';
import 'tasbeeh_wird_stage.dart';

/// Shared mode switcher + stage body reused cleanly across Mobile, Tablet, and Desktop Tasbeeh shells.
class TasbeehStageBody extends StatelessWidget {
  final bool twoColumns;
  final VoidCallback onCustomizeWird;

  const TasbeehStageBody({
    super.key,
    required this.twoColumns,
    required this.onCustomizeWird,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TasbeehCubit>();

    return BlocSelector<TasbeehCubit, TasbeehState, TasbeehMode>(
      selector: (state) => state.mode,
      builder: (_, mode) {
        final isWirdMode = mode == TasbeehMode.wird;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomSegmentedControl(
              options: ['free_tasbeeh'.tr(), 'daily_wird'.tr()],
              selectedIndex: isWirdMode ? 1 : 0,
              onValueChanged: (idx) => cubit.setMode(
                idx == 1 ? TasbeehMode.wird : TasbeehMode.free,
              ),
            ),
            Gap(14.h),
            if (!isWirdMode)
              BlocBuilder<TasbeehCubit, TasbeehState>(
                buildWhen: (p, c) =>
                    p.items != c.items ||
                    p.selectedIndex != c.selectedIndex ||
                    p.target != c.target ||
                    p.sessionTotal != c.sessionTotal ||
                    p.lifetimeTotal != c.lifetimeTotal ||
                    p.isTargetReached != c.isTargetReached,
                builder: (_, state) => TasbeehFreeStage(
                  state: state,
                  cubit: cubit,
                  twoColumns: twoColumns,
                ),
              )
            else
              BlocBuilder<TasbeehCubit, TasbeehState>(
                buildWhen: (p, c) =>
                    p.wirdItems != c.wirdItems ||
                    p.activeWirdIndex != c.activeWirdIndex ||
                    p.isWirdCompleted != c.isWirdCompleted,
                builder: (_, state) => TasbeehWirdStage(
                  state: state,
                  cubit: cubit,
                  onCustomize: onCustomizeWird,
                  twoColumns: twoColumns,
                ),
              ),
          ],
        );
      },
    );
  }
}
