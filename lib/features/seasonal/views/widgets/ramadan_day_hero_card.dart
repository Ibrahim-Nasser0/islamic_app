import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/seasonal_entities.dart';

/// Top summary card showing today's Ramadan Suhoor/Imsak, Fajr, Iftar, and Last Third.
class RamadanDayHeroCard extends StatelessWidget {
  final int hijriYear;
  final RamadanImsakiyahDay day;

  const RamadanDayHeroCard({
    super.key,
    required this.hijriYear,
    required this.day,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final locale = context.locale.languageCode;
    final imsakStr = DateFormat('hh:mm a', locale).format(day.imsak);
    final fajrStr = DateFormat('hh:mm a', locale).format(day.fajr);
    final iftarStr = DateFormat('hh:mm a', locale).format(day.maghrib);
    final qiyamStr = DateFormat('hh:mm a', locale).format(day.lastThirdStart);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
        ),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.45),
          width: 0.95,
        ),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.brightness_3_rounded,
                size: 18.sp,
                color: AppColors.accentLight,
              ),
              Gap(8.w),
              Expanded(
                child: Text(
                  'ramadan_day_heading'.tr(namedArgs: {
                    'day': '${day.ramadanDay}',
                    'year': '$hijriYear',
                  }),
                  style: TextStyle(
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.quranPage,
                  ),
                ),
              ),
            ],
          ),
          Gap(12.h),
          Row(
            children: [
              Expanded(
                child: _TimePill(
                  label: 'ramadan_imsak_label'.tr(),
                  value: imsakStr,
                ),
              ),
              Gap(8.w),
              Expanded(
                child: _TimePill(
                  label: 'ramadan_fajr_label'.tr(),
                  value: fajrStr,
                ),
              ),
              Gap(8.w),
              Expanded(
                child: _TimePill(
                  label: 'ramadan_iftar_label'.tr(),
                  value: iftarStr,
                ),
              ),
            ],
          ),
          Gap(10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'ramadan_last_third_note'.tr(namedArgs: {'time': qiyamStr}),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.accentLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimePill extends StatelessWidget {
  final String label;
  final String value;

  const _TimePill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.accentLight.withValues(alpha: 0.25),
          width: 0.7,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5.sp,
              color: AppColors.accentLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          Gap(2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.quranPage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
