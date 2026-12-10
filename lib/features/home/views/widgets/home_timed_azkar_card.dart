import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../azkar/presentation/cubit/timed_azkar_state.dart';
import 'timed_azkar_dhikr_box.dart';

/// Current-time Azkar Sanctuary card unified visually with [DailyHadithHighlightCard].
/// Shows only the active time slot right now and links cleanly to the Azkar tab.
class HomeTimedAzkarCard extends StatelessWidget {
  final VoidCallback? onOpenAllAzkar;

  const HomeTimedAzkarCard({super.key, this.onOpenAllAzkar});

  IconData _periodIcon(AzkarTimePeriod period) => switch (period) {
        AzkarTimePeriod.wakingUp => Icons.wb_twilight_rounded,
        AzkarTimePeriod.morning => Icons.wb_sunny_rounded,
        AzkarTimePeriod.evening => FlutterIslamicIcons.solidCrescentMoon,
        AzkarTimePeriod.sleep => FlutterIslamicIcons.crescentMoon,
      };

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return BlocBuilder<TimedAzkarCubit, TimedAzkarState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading ||
          prev.category != curr.category ||
          prev.selectedPeriod != curr.selectedPeriod ||
          prev.recommendedPeriod != curr.recommendedPeriod,
      builder: (context, state) {
        if (state.isLoading || state.category == null) {
          return CustomSkeleton(height: 196.h, borderRadius: 20);
        }

        final cat = state.category!;
        final active = state.activeDhikr;
        final isCompleted = active == null;
        final cubit = context.read<TimedAzkarCubit>();
        final ratio = cat.totalItems == 0
            ? 0.0
            : (cat.completedItems / cat.totalItems).clamp(0.0, 1.0);
        final currentStep = isCompleted
            ? cat.totalItems
            : (cat.items.indexWhere((i) => i.id == active.id) + 1)
                .clamp(1, cat.totalItems);
        final accent = isCompleted ? appColors.statusSuccess : appColors.accentGold;

        return SanctuaryEditorialCard(
          title: state.selectedPeriod.titleKey.tr(),
          leading: Icon(
            _periodIcon(state.selectedPeriod),
            size: 16.sp.clamp(15.0, 20.0),
            color: accent,
          ),
          secondaryBadgeText: 'timed_azkar_now_badge'.tr(),
          badgeText: '${cat.completedItems} / ${cat.totalItems}',
          topProgress: ratio,
          isSuccessAccent: isCompleted,
          body: isCompleted
              ? _CompletedNotice(onReset: cubit.resetCurrentPeriod)
              : TimedAzkarDhikrBox(
                  active: active,
                  currentStep: currentStep,
                  totalItems: cat.totalItems,
                  onTap: cubit.decrementActiveDhikr,
                ),
          footerLeading: Text(
            'timed_azkar_title'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp.clamp(10.0, 13.5),
              fontWeight: FontWeight.w600,
              color: appColors.textMuted,
            ),
          ),
          footerCtaLabel: onOpenAllAzkar != null
              ? 'timed_azkar_all_azkar_cta'.tr()
              : 'timed_azkar_open_all'.tr(),
          onFooterCtaTap: () async {
            AppHaptics.light();
            if (onOpenAllAzkar != null) {
              onOpenAllAzkar!();
              return;
            }
            await Navigator.pushNamed(
              context,
              Routes.azkarCategory,
              arguments: {'categoryId': state.selectedPeriod.categoryId},
            );
            if (context.mounted) cubit.reloadCurrent();
          },
        );
      },
    );
  }
}

class _CompletedNotice extends StatelessWidget {
  final VoidCallback onReset;
  const _CompletedNotice({required this.onReset});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Row(
      children: [
        Icon(Icons.verified_rounded, color: appColors.statusSuccess, size: 24.sp),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'timed_azkar_done_title'.tr(),
                style: TextStyle(
                  fontSize: 13.sp.clamp(12.0, 15.5),
                  fontWeight: FontWeight.bold,
                  color: appColors.statusSuccess,
                ),
              ),
              Gap(2.h),
              Text(
                'timed_azkar_done_desc'.tr(),
                style: TextStyle(
                  fontSize: 11.sp.clamp(10.0, 13.5),
                  color: appColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            AppHaptics.light();
            onReset();
          },
          child: Text(
            'timed_azkar_reset'.tr(),
            style: TextStyle(fontSize: 11.5.sp.clamp(10.5, 14.0)),
          ),
        ),
      ],
    );
  }
}
