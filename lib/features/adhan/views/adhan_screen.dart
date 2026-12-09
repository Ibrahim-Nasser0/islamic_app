import 'package:animate_do/animate_do.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;

import '../presentation/cubit/adhan_cubit.dart';
import '../presentation/cubit/adhan_state.dart';
import '../presentation/models/adhan_args.dart';
import '../presentation/models/adhan_atmosphere.dart';
import '../presentation/views/widgets/adhan_actions_bar.dart';
import '../presentation/views/widgets/adhan_atmospheric_background.dart';
import '../presentation/views/widgets/adhan_header.dart';
import '../presentation/views/widgets/adhan_post_duaa_card.dart';
import '../presentation/views/widgets/adhan_visualizer_wave.dart';

/// Full-screen celestial Adhan alert screen driven by [AdhanCubit].
class AdhanScreen extends StatelessWidget {
  final AdhanArgs? args;

  const AdhanScreen({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    final resolvedArgs = AdhanArgs.resolve(
      explicit: args,
      routeArgs: ModalRoute.of(context)?.settings.arguments,
    );

    return BlocProvider(
      create: (_) => di.sl<AdhanCubit>()..initialize(resolvedArgs),
      child: const _AdhanScreenBody(),
    );
  }
}

class _AdhanScreenBody extends StatelessWidget {
  const _AdhanScreenBody();

  Widget _maybeAnimate(
    BuildContext context,
    Widget child,
    Widget Function(Widget child) wrapper,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return wrapper(child);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<AdhanCubit>().dismissAdhan();
        }
      },
      child: Scaffold(
        body: BlocBuilder<AdhanCubit, AdhanState>(
          builder: (context, state) {
            final cubit = context.read<AdhanCubit>();
            void handleClose() {
              cubit.dismissAdhan();
              Navigator.of(context).pop();
            }

            return Stack(
              children: [
                AdhanAtmosphericBackground(prayerKey: state.args.prayerKey),
                SafeArea(
                  child: Column(
                    children: [
                      _maybeAnimate(
                        context,
                        AdhanHeader(
                          prayerName: state.args.resolveDisplayName(),
                          prayerTime: state.args.prayerTime,
                          muezzinName: state.muadhin.nameKey.tr(),
                          onClose: handleClose,
                        ),
                        (c) => FadeInDown(
                          duration: const Duration(milliseconds: 520),
                          child: c,
                        ),
                      ),
                      if (state.audioFailed) _AudioFallbackNotice(),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Gap(8.h),
                              _maybeAnimate(
                                context,
                                AdhanVisualizerWave(isPlaying: state.isPlaying),
                                (c) => FadeIn(
                                  duration: const Duration(milliseconds: 700),
                                  delay: const Duration(milliseconds: 160),
                                  child: c,
                                ),
                              ),
                              Gap(16.h),
                              _maybeAnimate(
                                context,
                                const AdhanPostDuaaCard(),
                                (c) => FadeInUp(
                                  duration: const Duration(milliseconds: 620),
                                  delay: const Duration(milliseconds: 280),
                                  child: c,
                                ),
                              ),
                              Gap(16.h),
                            ],
                          ),
                        ),
                      ),
                      _maybeAnimate(
                        context,
                        AdhanActionsBar(
                          isPlaying: state.isPlaying,
                          onStopAdhan: cubit.stopAdhan,
                          onClose: handleClose,
                        ),
                        (c) => SlideInUp(
                          duration: const Duration(milliseconds: 450),
                          child: c,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AudioFallbackNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.volume_off_rounded,
            size: 16.sp,
            color: AdhanAtmosphere.goldBright,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              'adhan_audio_error'.tr(),
              style: TextStyle(fontSize: 11.5.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
