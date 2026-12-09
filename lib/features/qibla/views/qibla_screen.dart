import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/qibla_cubit.dart';
import '../presentation/cubit/qibla_state.dart';
import 'widgets/qibla_calibration_hint.dart';
import 'widgets/qibla_compass_dial.dart';
import 'widgets/qibla_info_card.dart';
import 'widgets/qibla_status_views.dart';

/// Full-screen Qibla Compass Finder with isolated compass rebuilds and localized UI.
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QiblaCubit>()..initQibla(),
      child: const _QiblaContent(),
    );
  }
}

class _QiblaContent extends StatelessWidget {
  const _QiblaContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'qibla_direction'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: SafeArea(
        child: BlocBuilder<QiblaCubit, QiblaState>(
          buildWhen: (prev, curr) => prev.runtimeType != curr.runtimeType,
          builder: (context, state) {
            if (state is QiblaLoading || state is QiblaInitial) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomSkeleton(
                        width: 260.w,
                        height: 260.w,
                        borderRadius: 130,
                      ),
                      Gap(24.h),
                      CustomSkeleton(height: 80.h, borderRadius: 20),
                    ],
                  ),
                ),
              );
            }

            if (state is QiblaError) {
              return QiblaErrorView(messageKey: state.message);
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Column(
                children: [
                  const QiblaLocationBadge(),
                  Gap(18.h),
                  BlocBuilder<QiblaCubit, QiblaState>(
                    buildWhen: (prev, curr) =>
                        curr is QiblaLoaded &&
                        (prev is! QiblaLoaded || prev.data != curr.data),
                    builder: (context, liveState) {
                      if (liveState is! QiblaLoaded) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        children: [
                          Center(child: QiblaCompassDial(data: liveState.data)),
                          Gap(26.h),
                          QiblaInfoCard(data: liveState.data),
                        ],
                      );
                    },
                  ),
                  Gap(14.h),
                  BlocBuilder<QiblaCubit, QiblaState>(
                    buildWhen: (prev, curr) =>
                        curr is QiblaLoaded &&
                        (prev is! QiblaLoaded ||
                            prev.data.hasCompass != curr.data.hasCompass),
                    builder: (context, s) {
                      if (s is! QiblaLoaded) return const SizedBox.shrink();
                      return QiblaCalibrationHint(hasCompass: s.data.hasCompass);
                    },
                  ),
                  Gap(16.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
