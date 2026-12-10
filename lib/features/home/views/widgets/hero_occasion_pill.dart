import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/haptics.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';

/// Optional warm pill highlighting today's Islamic occasion, Sunnah fasting, or Friday.
class HeroOccasionPill extends StatelessWidget {
  final String label;
  final DayAtmosphere atmosphere;
  final VoidCallback? onTap;

  const HeroOccasionPill({
    super.key,
    required this.label,
    required this.atmosphere,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap == null ? null : () { AppHaptics.light(); onTap!(); },
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: atmosphere.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999.r),
              border: Border.all(color: atmosphere.accentColor.withValues(alpha: 0.38), width: 0.75),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 11.sp, color: atmosphere.accentColor),
                Gap(4.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.95)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
