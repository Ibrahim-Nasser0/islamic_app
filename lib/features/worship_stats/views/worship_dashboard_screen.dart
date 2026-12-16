import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../presentation/cubit/worship_stats_cubit.dart';
import 'widgets/worship_dashboard_body.dart';

/// Personal worship statistics dashboard screen pushed from shortcuts or settings.
class WorshipDashboardScreen extends StatelessWidget {
  const WorshipDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WorshipStatsCubit>()..loadDashboard(),
      child: const _WorshipDashboardScaffold(),
    );
  }
}

class _WorshipDashboardScaffold extends StatelessWidget {
  const _WorshipDashboardScaffold();

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'worship_dashboard_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: appColors.accentGold),
            iconSize: 21.sp.clamp(19.0, 24.0),
            tooltip: 'retry'.tr(),
            onPressed: () {
              AppHaptics.light();
              context.read<WorshipStatsCubit>().loadDashboard();
            },
          ),
        ],
      ),
      body: const WorshipDashboardBody(),
    );
  }
}
