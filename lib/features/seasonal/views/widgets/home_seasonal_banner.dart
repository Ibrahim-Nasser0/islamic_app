import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/seasonal_entities.dart';
import '../../presentation/cubit/seasonal_cubit.dart';
import '../../presentation/cubit/seasonal_state.dart';

/// Compact seasonal banner displayed in Home only during Ramadan, Eid, or Settings preview.
class HomeSeasonalBanner extends StatelessWidget {
  const HomeSeasonalBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SeasonalCubit, SeasonalState>(
      buildWhen: (p, c) =>
          p.isSeasonalActive != c.isSeasonalActive ||
          p.mode != c.mode ||
          p.resolution != c.resolution ||
          p.todayRamadanDay != c.todayRamadanDay,
      builder: (context, state) {
        if (!state.isSeasonalActive) return const SizedBox.shrink();
        final isRamadan = state.mode == SeasonalMode.ramadan;
        final isEidFitr = state.mode == SeasonalMode.eidAlFitr;
        final theme = Theme.of(context);
        final appColors = context.appColors;
        final locale = context.locale.languageCode;

        final String title;
        final String subtitle;
        if (isRamadan) {
          final today = state.todayRamadanDay;
          title = 'ramadan_banner_title'.tr(namedArgs: {
            'day': '${state.resolution.hijriDay}',
            'year': '${state.resolution.hijriYear}',
          });
          if (today != null) {
            final imsakStr = DateFormat('hh:mm a', locale).format(today.imsak);
            final iftarStr = DateFormat('hh:mm a', locale).format(today.maghrib);
            subtitle = 'ramadan_banner_sub'.tr(namedArgs: {
              'imsak': imsakStr,
              'iftar': iftarStr,
            });
          } else {
            subtitle = 'ramadan_open_imsakiyah'.tr();
          }
        } else {
          title = isEidFitr ? 'eid_fitr_title'.tr() : 'eid_adha_title'.tr();
          subtitle = 'eid_banner_sub'.tr();
        }

        return Container(
          margin: EdgeInsets.only(bottom: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            color: theme.colorScheme.surface,
            border: Border.all(
              color: appColors.accentGold.withValues(alpha: 0.45),
              width: 0.95,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: () {
                AppHaptics.light();
                AppRouter.navigateTo(
                  context,
                  isRamadan ? Routes.ramadanMode : Routes.eidMode,
                );
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: appColors.accentGold.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRamadan
                            ? Icons.brightness_3_rounded
                            : Icons.celebration_rounded,
                        size: 20.sp,
                        color: appColors.accentGold,
                      ),
                    ),
                    Gap(12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.bold,
                              color: appColors.textPrimary,
                            ),
                          ),
                          Gap(2.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap(8.w),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15.sp,
                      color: appColors.accentGold,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
