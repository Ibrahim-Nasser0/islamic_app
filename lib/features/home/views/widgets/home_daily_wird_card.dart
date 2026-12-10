import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../quran/presentation/cubit/daily_wird_state.dart';
import 'daily_wird_actions_bar.dart';
import 'daily_wird_verses_box.dart';

/// Sequential Mushaf Daily Quran Wird card unified on [SanctuaryEditorialCard].
class HomeDailyWirdCard extends StatelessWidget {
  const HomeDailyWirdCard({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<DailyWirdCubit, DailyWirdState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading ||
          prev.slice != curr.slice ||
          prev.isCompletedForCurrentBatch != curr.isCompletedForCurrentBatch ||
          prev.dailyCount != curr.dailyCount,
      builder: (context, state) {
        if (state.isLoading || state.slice == null) {
          return CustomSkeleton(height: 220.h, borderRadius: 20);
        }

        final slice = state.slice!;
        final first = slice.verses.first;
        final cubit = context.read<DailyWirdCubit>();
        final completed = state.isCompletedForCurrentBatch;
        final accent = completed ? appColors.statusSuccess : appColors.accentGold;
        final surahBadge = 'daily_wird_surah_prefix'.tr(
          namedArgs: {'name': first.surahNameAr},
        );
        final secondaryBadge = completed
            ? 'daily_wird_completed_badge'.tr()
            : 'daily_wird_page'.tr(namedArgs: {'page': '${first.pageNumber}'});

        return SanctuaryEditorialCard(
          title: 'daily_wird_title'.tr(),
          leading: Icon(
            FlutterIslamicIcons.solidQuran2,
            size: 16.sp.clamp(15.0, 20.0),
            color: accent,
          ),
          secondaryBadgeText: secondaryBadge,
          badgeText: surahBadge,
          topProgress: slice.khatmahProgress,
          isSuccessAccent: completed,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DailyWirdVersesBox(slice: slice),
              Gap(12.h),
              DailyWirdActionsBar(
                slice: slice,
                cubit: cubit,
                completed: completed,
              ),
            ],
          ),
          footerLeading: Text(
            'daily_wird_progress'.tr(namedArgs: {
              'current': '${slice.endGlobalAyah}',
              'total': '${slice.totalQuranVerses}',
            }),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp.clamp(10.0, 13.5),
              fontWeight: FontWeight.w600,
              color: appColors.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          footerCtaLabel: 'daily_wird_open_mushaf'.tr(),
          onFooterCtaTap: () {
            AppHaptics.light();
            AppRouter.navigateTo(
              context,
              Routes.quranReader,
              arguments: {
                'surahNumber': first.surahNumber,
                'initialAyah': first.ayahNumber,
              },
            );
          },
        );
      },
    );
  }
}
