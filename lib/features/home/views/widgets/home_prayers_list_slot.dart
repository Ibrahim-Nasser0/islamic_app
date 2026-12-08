import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/dialogs.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../domain/entities/prayer_time_entry.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import '../../presentation/cubit/prayer_times_state.dart';
import 'today_prayers_horizontal_list.dart';

/// Home prayers list slot supporting frosted custom dialog prayer check-in.
class HomePrayersListSlot extends StatelessWidget {
  const HomePrayersListSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final completed = context.select<WorshipCheckinCubit, Set<PrayerType>>(
      (c) => c.state,
    );

    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      buildWhen: (prev, curr) =>
          !(prev is PrayerTimesLoaded && curr is PrayerTimesLoaded) ||
          prev.schedule != curr.schedule,
      builder: (context, state) {
        if (state is PrayerTimesLoaded) {
          final prayers = state.schedule.prayers;
          return TodayPrayersHorizontalList(
            prayers: prayers,
            completedPrayers: completed,
            onPrayerTap: (idx) => _confirmPrayerToggle(
              context,
              prayers[idx],
              completed.contains(prayers[idx].type),
            ),
          );
        }
        return CustomSkeleton(height: 124.h, borderRadius: 17);
      },
    );
  }

  Future<void> _confirmPrayerToggle(
    BuildContext context,
    PrayerTimeEntry prayer,
    bool isAlreadyDone,
  ) async {
    if (prayer.type == PrayerType.sunrise) return;
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final locale = context.locale.languageCode;
    final prayerName = locale == 'ar' ? prayer.nameAr : prayer.nameEn;
    final formattedTime = DateFormat('hh:mm a', locale).format(prayer.time);

    final confirmed = await AppDialogs.confirm(
      context,
      title: isAlreadyDone
          ? 'worship_unmark_prayer_title'.tr(namedArgs: {'prayer': prayerName})
          : 'worship_mark_prayer_title'.tr(namedArgs: {'prayer': prayerName}),
      message: isAlreadyDone
          ? 'worship_prayer_unmark_msg'.tr(
              namedArgs: {'prayer': prayerName, 'time': formattedTime},
            )
          : 'worship_prayer_dialog_msg'.tr(
              namedArgs: {'prayer': prayerName, 'time': formattedTime},
            ),
      confirmText:
          isAlreadyDone ? 'worship_unmark_btn' : 'worship_confirm_prayed_btn',
      cancelText: 'cancel',
      icon: isAlreadyDone ? Icons.check_circle_rounded : prayer.icon,
      iconColor: isAlreadyDone ? appColors.accentGold : theme.colorScheme.primary,
      confirmButtonColor: theme.colorScheme.primary,
    );

    if (confirmed == true && context.mounted) {
      await context.read<WorshipCheckinCubit>().togglePrayer(prayer.type);
    }
  }
}
