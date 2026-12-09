import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../presentation/cubit/eid_audio_cubit.dart';

/// Compact sanctuary audio bar playing compressed Eid Takbeerat inside EidModeScreen.
class EidTakbeeratPlayerBar extends StatelessWidget {
  const EidTakbeeratPlayerBar({super.key});

  String _fmt(Duration d) {
    final totalSec = d.inSeconds;
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return BlocBuilder<EidAudioCubit, EidAudioState>(
      buildWhen: (p, c) =>
          p.isPlaying != c.isPlaying ||
          p.isLooping != c.isLooping ||
          p.position != c.position ||
          p.duration != c.duration,
      builder: (context, state) {
        final cubit = context.read<EidAudioCubit>();
        return Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: appColors.accentGold.withValues(alpha: 0.35),
              width: 0.85,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    button: true,
                    label: (state.isPlaying
                            ? 'eid_takbeer_pause_tooltip'
                            : 'eid_takbeer_play_tooltip')
                        .tr(),
                    child: Tooltip(
                      message: (state.isPlaying
                              ? 'eid_takbeer_pause_tooltip'
                              : 'eid_takbeer_play_tooltip')
                          .tr(),
                      child: InkWell(
                        onTap: () {
                          AppHaptics.medium();
                          cubit.togglePlayPause();
                        },
                        borderRadius: BorderRadius.circular(999.r),
                        child: Container(
                          width: 48.w,
                          height: 48.w,
                          decoration: BoxDecoration(
                            color: appColors.accentGold.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: appColors.accentGold.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Icon(
                            state.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: appColors.accentGold,
                            size: 24.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'eid_takbeer_player_title'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: appColors.textPrimary,
                          ),
                        ),
                        Gap(2.h),
                        Text(
                          'eid_takbeer_audio_source'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            color: appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'eid_takbeer_loop_tip'.tr(),
                    onPressed: () {
                      AppHaptics.selection();
                      cubit.toggleLoop();
                    },
                    icon: Icon(
                      state.isLooping
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      size: 20.sp,
                      color: state.isLooping
                          ? appColors.accentGold
                          : appColors.textMuted,
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2.5,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                ),
                child: Slider(
                  value: state.progress,
                  activeColor: appColors.accentGold,
                  inactiveColor: appColors.surfaceSubtle,
                  onChanged: cubit.seekRatio,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _fmt(state.position),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: appColors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    _fmt(state.duration),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: appColors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
