import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/extensions.dart';

/// Shared Eid celebration gradient banner displaying Eid al-Fitr / al-Adha greeting.
class EidHeroBanner extends StatelessWidget {
  final bool isFitr;

  const EidHeroBanner({super.key, required this.isFitr});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(18.r.clamp(14.0, 22.0)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r.clamp(16.0, 24.0)),
        gradient: LinearGradient(
          colors: [
            appColors.emeraldBevelTop,
            appColors.emeraldBevelBottom,
          ],
        ),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.48),
        ),
      ),
      child: Column(
        children: [
          Text(
            isFitr ? 'eid_fitr_title'.tr() : 'eid_adha_title'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp.clamp(16.0, 22.0),
              fontWeight: FontWeight.bold,
              color: AppColors.quranPage,
            ),
          ),
          Gap(4.h.clamp(3.0, 8.0)),
          Text(
            'eid_greeting_phrase'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp.clamp(12.0, 16.0),
              color: AppColors.accentLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
