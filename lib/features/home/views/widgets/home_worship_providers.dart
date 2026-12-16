import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../azkar/presentation/cubit/timed_azkar_state.dart';
import '../../../hadith/data/datasources/hadith_local_data_source.dart';
import '../../../hadith/data/repositories/hadith_repository_impl.dart';
import '../../../hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../quran/presentation/cubit/daily_wird_state.dart';
import '../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_stats_cubit.dart';
import '../../domain/entities/prayer_time_entry.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';

/// Supplies Home Cubits and keeps [WorshipStatsCubit] synced live on worship actions.
class HomeWorshipProviders extends StatelessWidget {
  final Widget child;

  const HomeWorshipProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final sharedPrayerCubit = context.read<PrayerTimesCubit?>();
    return MultiBlocProvider(
      providers: [
        if (sharedPrayerCubit != null)
          BlocProvider.value(value: sharedPrayerCubit)
        else
          BlocProvider(create: (_) => sl<PrayerTimesCubit>()..loadPrayerTimes()),
        BlocProvider(create: (_) => sl<PermissionReadinessCubit>()..refresh()),
        BlocProvider.value(value: sl<TimedAzkarCubit>()..ensureLoaded()),
        BlocProvider.value(value: sl<DailyWirdCubit>()..loadWird()),
        if (sl.isRegistered<DailyHadithCubit>())
          BlocProvider.value(value: sl<DailyHadithCubit>()..loadDailyHadith())
        else
          BlocProvider(create: (_) => DailyHadithCubit(repository: HadithRepositoryImpl(localDataSource: HadithLocalDataSourceImpl()))..loadDailyHadith()),
        if (sl.isRegistered<WorshipCheckinCubit>())
          BlocProvider.value(value: sl<WorshipCheckinCubit>()..loadToday())
        else
          BlocProvider(create: (_) => WorshipCheckinCubit()),
        if (sl.isRegistered<DailySalawatCubit>())
          BlocProvider.value(value: sl<DailySalawatCubit>()..loadToday())
        else
          BlocProvider(create: (_) => DailySalawatCubit()),
        if (sl.isRegistered<SeasonalCubit>())
          BlocProvider.value(value: sl<SeasonalCubit>()..refresh())
        else
          BlocProvider(create: (_) => SeasonalCubit()..refresh()),
        if (sl.isRegistered<WorshipStatsCubit>())
          BlocProvider(create: (_) => sl<WorshipStatsCubit>()..loadDashboard(windowDays: 7))
        else
          BlocProvider(create: (_) => WorshipStatsCubit()),
      ],
      child: _StatsAutoRefreshBridge(child: child),
    );
  }
}

class _StatsAutoRefreshBridge extends StatelessWidget {
  final Widget child;

  const _StatsAutoRefreshBridge({required this.child});

  void _refreshStats(BuildContext context) {
    context.read<WorshipStatsCubit>().loadDashboard(windowDays: 7);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<WorshipCheckinCubit, Set<PrayerType>>(
          listener: (ctx, _) => _refreshStats(ctx),
        ),
        BlocListener<DailySalawatCubit, int>(
          listener: (ctx, _) => _refreshStats(ctx),
        ),
        BlocListener<TimedAzkarCubit, TimedAzkarState>(
          listenWhen: (p, c) =>
              p.category?.isAllCompleted != c.category?.isAllCompleted ||
              p.selectedPeriod != c.selectedPeriod,
          listener: (ctx, _) => _refreshStats(ctx),
        ),
        BlocListener<DailyWirdCubit, DailyWirdState>(
          listenWhen: (p, c) =>
              p.isCompletedForCurrentBatch != c.isCompletedForCurrentBatch ||
              p.slice?.endGlobalAyah != c.slice?.endGlobalAyah,
          listener: (ctx, _) => _refreshStats(ctx),
        ),
      ],
      child: child,
    );
  }
}
