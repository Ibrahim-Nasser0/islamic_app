import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/qibla_cubit.dart';
import '../presentation/cubit/qibla_state.dart';
import 'widgets/desktop/qibla_desktop_layout.dart';
import 'widgets/mobile/qibla_mobile_layout.dart';
import 'widgets/qibla_status_views.dart';
import 'widgets/tablet/qibla_tablet_layout.dart';

/// Full-screen Qibla Compass Finder with isolated compass rebuilds & 3-tier adaptive UI.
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
          buildWhen: (prev, curr) =>
              prev.runtimeType != curr.runtimeType ||
              (prev is QiblaLoaded &&
                  curr is QiblaLoaded &&
                  prev.data != curr.data),
          builder: (context, state) {
            if (state is QiblaLoading || state is QiblaInitial) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24.r.clamp(16.0, 28.0)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomSkeleton(
                          width: 260.w.clamp(210.0, 290.0),
                          height: 260.w.clamp(210.0, 290.0),
                          borderRadius: 130,
                        ),
                        Gap(24.h),
                        CustomSkeleton(height: 80.h.clamp(68.0, 96.0), borderRadius: 20),
                      ],
                    ),
                  ),
                ),
              );
            }

            if (state is QiblaError) {
              return QiblaErrorView(messageKey: state.message);
            }

            if (state is! QiblaLoaded) {
              return const SizedBox.shrink();
            }

            return AdaptiveLayoutBuilder.tiered(
              mobile: AdaptiveTierSlot.all(
                (ctx, constraints, spec) =>
                    QiblaMobileLayout(data: state.data, spec: spec),
              ),
              tablet: AdaptiveTierSlot.all(
                (ctx, constraints, spec) =>
                    QiblaTabletLayout(data: state.data, spec: spec),
              ),
              desktop: AdaptiveTierSlot.all(
                (ctx, constraints, spec) =>
                    QiblaDesktopLayout(data: state.data, spec: spec),
              ),
            );
          },
        ),
      ),
    );
  }
}
