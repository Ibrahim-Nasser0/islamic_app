import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import '../../presentation/cubit/prayer_times_state.dart';
import '../../presentation/models/hero_daily_highlights_helper.dart';
import 'home_location_handler.dart';
import 'kaaba_atmospheric_hero_card.dart';

/// Connects [KaabaAtmosphericHeroCard] to live prayer schedule, Hijri occasions, and daily check-in.
class HomeHeroCardSlot extends StatelessWidget {
  const HomeHeroCardSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final completedPrayersCount = context.select<WorshipCheckinCubit, int>(
      (cubit) => cubit.state.length,
    );

    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is! PrayerTimesLoaded) {
          return CustomSkeleton(height: 240.h, borderRadius: 22);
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

        return KaabaAtmosphericHeroCard(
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
          sunriseTime: highlights.sunriseTime,
          lastThirdTime: highlights.lastThirdTime,
          completedPrayersCount: completedPrayersCount,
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
            if (context.mounted) {
              context.read<WorshipCheckinCubit>().loadToday();
            }
          },
        );
      },
    );
  }
}
