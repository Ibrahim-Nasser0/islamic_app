import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive_content_frame.dart';
import '../../../../core/responsive/window_size_class.dart';
import '../../../../core/services/location_preference_service.dart';
import '../../../azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../../hadith/data/datasources/hadith_local_data_source.dart';
import '../../../hadith/data/repositories/hadith_repository_impl.dart';
import '../../../hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import '../../presentation/cubit/prayer_times_state.dart';
import 'compact_pinned_hero_card.dart';
import 'home_location_handler.dart';
import 'home_prayer_slivers.dart';

/// Tab 0: Home & Prayer Times backed by [CustomScrollView] and pinned mini Hero HUD.
class HomePrayerView extends StatelessWidget {
  final VoidCallback? onOpenAzkarTab;

  const HomePrayerView({super.key, this.onOpenAzkarTab});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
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
      ],
      child: _HomePrayerContent(onOpenAzkarTab: onOpenAzkarTab),
    );
  }
}

class _HomePrayerContent extends StatefulWidget {
  final VoidCallback? onOpenAzkarTab;

  const _HomePrayerContent({this.onOpenAzkarTab});

  @override
  State<_HomePrayerContent> createState() => _HomePrayerContentState();
}

class _HomePrayerContentState extends State<_HomePrayerContent> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showPinnedHero = ValueNotifier<bool>(false);
  final GlobalKey _heroCardKey = GlobalKey();
  final GlobalKey _viewportKey = GlobalKey();
  double? _heroHideOffset;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    LocationPreferenceService.locationVersion.addListener(_onLocationChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeroThreshold());
  }

  void _onLocationChanged() {
    if (mounted) context.read<PrayerTimesCubit>().loadPrayerTimes();
  }

  @override
  void dispose() {
    LocationPreferenceService.locationVersion.removeListener(_onLocationChanged);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _showPinnedHero.dispose();
    super.dispose();
  }

  void _measureHeroThreshold() {
    if (!mounted) return;
    final heroBox = _heroCardKey.currentContext?.findRenderObject();
    final viewBox = _viewportKey.currentContext?.findRenderObject();
    if (heroBox is RenderBox &&
        heroBox.attached &&
        viewBox != null &&
        _scrollController.hasClients) {
      final bottomY = heroBox
          .localToGlobal(Offset(0, heroBox.size.height), ancestor: viewBox)
          .dy;
      _heroHideOffset = (_scrollController.offset + bottomY - 76.0).clamp(120.0, 900.0);
      _onScroll();
    }
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    if (_heroHideOffset == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeroThreshold());
    }
    final threshold = _heroHideOffset ?? 210.0;
    final shouldPin = _scrollController.offset >= threshold;
    if (shouldPin != _showPinnedHero.value) {
      _showPinnedHero.value = shouldPin;
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = context.bottomNavClearance();

    return BlocListener<PrayerTimesCubit, PrayerTimesState>(
      listenWhen: (prev, curr) =>
          curr is PrayerTimesLoaded &&
          (prev is! PrayerTimesLoaded || prev.schedule != curr.schedule),
      listener: (context, state) {
        if (state is PrayerTimesLoaded) {
          context.read<TimedAzkarCubit>().loadForCurrentTime(schedule: state.schedule);
          WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeroThreshold());
        }
      },
      child: Stack(
        key: _viewportKey,
        children: [
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: HomePrayerSlivers.build(
              context,
              heroKey: _heroCardKey,
              bottomClearance: bottomPad,
              onOpenAzkarTab: widget.onOpenAzkarTab,
            ),
          ),
          Positioned(
            top: 8.h,
            left: 0,
            right: 0,
            child: ResponsiveContentFrame(
              child: ValueListenableBuilder<bool>(
                valueListenable: _showPinnedHero,
                builder: (context, visible, _) =>
                    BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
                  buildWhen: (prev, curr) =>
                      visible || prev.runtimeType != curr.runtimeType,
                  builder: (context, state) {
                    if (state is! PrayerTimesLoaded) return const SizedBox.shrink();
                    final schedule = state.schedule;
                    final lang = context.locale.languageCode;
                    final isAr = lang == 'ar';
                    return CompactPinnedHeroCard(
                      visible: visible,
                      location: schedule.getLocalizedLocation(lang),
                      nextPrayerName: isAr ? schedule.nextPrayer.nameAr : schedule.nextPrayer.nameEn,
                      nextPrayerTime: DateFormat('hh:mm a', lang).format(schedule.nextPrayer.time),
                      remainingTime: state.formattedRemainingTime,
                      intervalProgress: state.intervalProgress,
                      isManualLocation: state.isManualLocation,
                      onLocationTap: () => handleHomeLocationTap(context),
                      onTapToTop: _scrollToTop,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
