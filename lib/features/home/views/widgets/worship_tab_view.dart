import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../worship_stats/presentation/cubit/worship_stats_cubit.dart';
import '../../../worship_stats/views/widgets/worship_dashboard_body.dart';
import '../../../worship_stats/views/widgets/worship_dashboard_skeleton.dart';

/// Lazy Worship Statistics tab embedded inside [HomeScreen] navigation shell.
/// Defers instantiation until first visit and refreshes counters on re-entry.
class WorshipTabView extends StatefulWidget {
  final bool isActive;

  const WorshipTabView({super.key, required this.isActive});

  @override
  State<WorshipTabView> createState() => _WorshipTabViewState();
}

class _WorshipTabViewState extends State<WorshipTabView> {
  WorshipStatsCubit? _cubit;
  bool _activated = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _activateAndLoad();
    }
  }

  @override
  void didUpdateWidget(covariant WorshipTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      if (!_activated) {
        _activateAndLoad();
      } else {
        _cubit?.loadDashboard();
      }
    }
  }

  void _activateAndLoad() {
    _activated = true;
    if (sl.isRegistered<WorshipStatsCubit>()) {
      _cubit ??= sl<WorshipStatsCubit>()..loadDashboard();
    }
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_activated) return const SizedBox.shrink();
    final cubit = _cubit;
    if (cubit == null) return const WorshipDashboardSkeleton();

    return BlocProvider<WorshipStatsCubit>.value(
      value: cubit,
      child: const WorshipDashboardBody(),
    );
  }
}
