import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import '../../presentation/cubit/prayer_times_state.dart';
import '../../presentation/models/hero_daily_highlights_helper.dart';
import 'home_location_handler.dart';
import 'kaaba_atmospheric_hero_card.dart';

/// Connects [KaabaAtmosphericHeroCard] to prayer times, Salawat (+1), Wird, & Hijri occasions.
class HomeHeroCardSlot extends StatelessWidget {
  final bool widescreenDesktop;

  const HomeHeroCardSlot({super.key, this.widescreenDesktop = false});

  @override
  Widget build(BuildContext context) {
    final completedPrayersCount = context.select<WorshipCheckinCubit, int>((c) => c.state.length);
    final salawatCount = context.select<DailySalawatCubit, int>((c) => c.state);
    final wirdSnapshot = context.select<DailyWirdCubit, ({bool done, int count, int surah, int ayah})>(
      (c) => (
        done: c.state.isCompletedForCurrentBatch,
        count: c.state.dailyCount,
        surah: c.state.slice?.verses.first.surahNumber ?? 1,
        ayah: c.state.slice?.verses.first.ayahNumber ?? 1,
      ),
    );

    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is! PrayerTimesLoaded) {
          return CustomSkeleton(height: 230.h, borderRadius: 20);
        }

        final schedule = state.schedule;
        final next = schedule.nextPrayer;
        final prev = schedule.currentPrayer;
        final lang = context.locale.languageCode;
        final isAr = lang == 'ar';
        final prevLabel = prev == null
            ? null
            : '${isAr ? prev.nameAr : prev.nameEn} ${DateFormat('hh:mm a', lang).format(prev.time)}';
        final hijriOffset = di.sl.isRegistered<SettingsLocalDataSource>()
            ? di.sl<SettingsLocalDataSource>().getHijriDayOffset()
            : 0;
        final highlights = HeroDailyHighlights.fromSchedule(
          schedule,
          langCode: lang,
          hijriDayOffset: hijriOffset,
        );

        final (IconData anchorIcon, String anchorLabel, String anchorVal, bool anchorHi, VoidCallback? anchorTap) =
            switch (highlights.smartAnchorKind) {
          HeroSmartAnchorKind.sunrise => (
              Icons.wb_twilight_rounded,
              'hero_sunrise_label'.tr(),
              highlights.sunriseTime,
              false,
              null,
            ),
          HeroSmartAnchorKind.lastThird => (
              Icons.nights_stay_rounded,
              'hero_last_third_label'.tr(),
              highlights.lastThirdTime,
              false,
              null,
            ),
          HeroSmartAnchorKind.dailyWird => (
              wirdSnapshot.done ? Icons.check_circle_rounded : FlutterIslamicIcons.solidQuran2,
              'hero_wird_today_label'.tr(),
              wirdSnapshot.done
                  ? 'hero_wird_done_value'.tr()
                  : 'worship_khatma_ayahs_value'.tr(namedArgs: {'count': '${wirdSnapshot.count}'}),
              wirdSnapshot.done,
              () => Navigator.pushNamed(
                    context,
                    Routes.quranReader,
                    arguments: {'surahNumber': wirdSnapshot.surah, 'initialAyah': wirdSnapshot.ayah},
                  ),
            ),
        };

        return KaabaAtmosphericHeroCard(
          widescreenDesktop: widescreenDesktop,
          location: schedule.getLocalizedLocation(lang),
          hijriDate: schedule.getHijriDate(lang),
          gregorianDate: DateFormat('d MMMM yyyy', lang).format(schedule.date),
          nextPrayerName: isAr ? next.nameAr : next.nameEn,
          nextPrayerTime: DateFormat('hh:mm a', lang).format(next.time),
          remainingTime: state.formattedRemainingTime,
          prevPrayerLabel: prevLabel,
          intervalProgress: state.intervalProgress,
          isManualLocation: state.isManualLocation,
          isRefreshingLocation: state.isRefreshingLocation,
          completedPrayersCount: completedPrayersCount,
          salawatCount: salawatCount,
          smartAnchorIcon: anchorIcon,
          smartAnchorLabel: anchorLabel,
          smartAnchorValue: anchorVal,
          smartAnchorHighlight: anchorHi,
          todayOccasionLabel: highlights.occasionLabel,
          onLocationTap: () => handleHomeLocationTap(context),
          onDateTap: () async {
            await Navigator.pushNamed(context, Routes.hijriCalendar);
            if (context.mounted) {
              context.read<PrayerTimesCubit>().loadPrayerTimes();
              context.read<SeasonalCubit>().refresh();
            }
          },
          onWorshipTap: () async {
            await Navigator.pushNamed(context, Routes.worshipStats);
            if (context.mounted) context.read<WorshipCheckinCubit>().loadToday();
          },
          onSalawatTap: () => context.read<DailySalawatCubit>().increment(),
          onSmartAnchorTap: anchorTap,
        );
      },
    );
  }
}
