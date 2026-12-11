import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_bottom_sheet.dart';
import '../domain/entities/tasbeeh_feedback_mode.dart';
import '../presentation/cubit/tasbeeh_cubit.dart';
import '../presentation/cubit/tasbeeh_state.dart';
import 'widgets/desktop/tasbeeh_desktop_layout.dart';
import 'widgets/mobile/tasbeeh_mobile_layout.dart';
import 'widgets/tablet/tasbeeh_tablet_layout.dart';
import 'widgets/wird_customization_sheet.dart';

/// Full-screen Smart Tasbeeh delegating layout to Mobile / Tablet / Desktop shells.
class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TasbeehCubit>(),
      child: const _TasbeehContent(),
    );
  }
}

class _TasbeehContent extends StatelessWidget {
  const _TasbeehContent();

  void _openCustomizationSheet(BuildContext context) {
    final cubit = context.read<TasbeehCubit>();
    showCustomBottomSheet(
      context: context,
      child: BlocProvider.value(
        value: cubit,
        child: BlocBuilder<TasbeehCubit, TasbeehState>(
          buildWhen: (prev, curr) => prev.wirdItems != curr.wirdItems,
          builder: (ctx, state) => WirdCustomizationSheet(
            items: state.wirdItems,
            onToggle: cubit.toggleWirdItem,
            onTargetChanged: cubit.updateWirdItemTarget,
            onApplyAllTargets: cubit.setAllTargets,
            onAddCustom: cubit.addCustomWirdItem,
            onDeleteCustom: cubit.removeWirdItem,
          ),
        ),
      ),
    );
  }

  IconData _feedbackIcon(TasbeehFeedbackMode mode) => switch (mode) {
        TasbeehFeedbackMode.haptic => Icons.vibration_rounded,
        TasbeehFeedbackMode.soundAndHaptic => Icons.volume_up_rounded,
        TasbeehFeedbackMode.silent => Icons.volume_off_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final cubit = context.read<TasbeehCubit>();

    return BlocListener<TasbeehCubit, TasbeehState>(
      listenWhen: (prev, curr) => !prev.isWirdCompleted && curr.isWirdCompleted,
      listener: (context, _) =>
          context.showSuccessSnackBar('all_wird_completed'.tr()),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'smart_tasbeeh'.tr(),
          showBackButton: true,
          showSettingsButton: false,
          extraActions: [
            BlocSelector<TasbeehCubit, TasbeehState, TasbeehFeedbackMode>(
              selector: (state) => state.feedbackMode,
              builder: (_, feedbackMode) => IconButton(
                icon: Icon(
                  _feedbackIcon(feedbackMode),
                  color: appColors.accentGold,
                ),
                iconSize: 21.sp,
                tooltip: feedbackMode.labelKey.tr(),
                onPressed: cubit.cycleFeedbackMode,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: AdaptiveLayoutBuilder.tiered(
            mobile: AdaptiveTierSlot.all(
              (ctx, _, spec) => TasbeehMobileLayout(
                spec: spec,
                onCustomizeWird: () => _openCustomizationSheet(ctx),
              ),
            ),
            tablet: AdaptiveTierSlot.all(
              (ctx, _, spec) => TasbeehTabletLayout(
                spec: spec,
                onCustomizeWird: () => _openCustomizationSheet(ctx),
              ),
            ),
            desktop: AdaptiveTierSlot.all(
              (ctx, _, spec) => TasbeehDesktopLayout(
                spec: spec,
                onCustomizeWird: () => _openCustomizationSheet(ctx),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
