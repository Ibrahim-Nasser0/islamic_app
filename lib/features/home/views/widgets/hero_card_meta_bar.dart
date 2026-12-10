import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';

/// Compact unified top header pairing frosted Location chip, inline Occasion ribbon, & Dates.
class HeroCardMetaBar extends StatelessWidget {
  final String location;
  final String hijriDate;
  final String gregorianDate;
  final String? todayOccasionLabel;
  final DayAtmosphere atmosphere;
  final bool isManualLocation;
  final bool isRefreshingLocation;
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;

  const HeroCardMetaBar({
    super.key,
    required this.location,
    required this.hijriDate,
    required this.gregorianDate,
    this.todayOccasionLabel,
    required this.atmosphere,
    this.isManualLocation = false,
    this.isRefreshingLocation = false,
    this.onLocationTap,
    this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;

    final locationChip = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: isRefreshingLocation ? null : () { AppHaptics.light(); onLocationTap?.call(); },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w.clamp(8.0, 13.0), vertical: 5.5.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20), width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRefreshingLocation
                    ? Icons.hourglass_top_rounded
                    : (isManualLocation ? Icons.location_on_rounded : Icons.my_location_rounded),
                size: 13.5.sp.clamp(12.0, 16.0),
                color: accent,
              ),
              Gap(5.w.clamp(4.0, 7.0)),
              Flexible(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.sp.clamp(11.0, 14.5), fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.96)),
                ),
              ),
              if (!isRefreshingLocation) ...[
                Gap(3.w),
                Icon(Icons.keyboard_arrow_down_rounded, size: 14.sp.clamp(12.5, 17.0), color: Colors.white.withValues(alpha: 0.68)),
              ],
            ],
          ),
        ),
      ),
    );

    final occasionTag = todayOccasionLabel != null && todayOccasionLabel!.isNotEmpty
        ? Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onDateTap == null ? null : () { AppHaptics.light(); onDateTap!(); },
              borderRadius: BorderRadius.circular(9.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 7.5.w.clamp(6.0, 10.0), vertical: 3.h),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(color: accent.withValues(alpha: 0.25), width: 0.7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RubElHizbMark(size: 9.w.clamp(8.5, 11.5), color: accent),
                    Gap(4.5.w.clamp(3.5, 6.0)),
                    Flexible(
                      child: Text(
                        todayOccasionLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5.sp.clamp(10.0, 13.5), fontWeight: FontWeight.w700, color: accent.withValues(alpha: 0.96)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        : null;

    final dateColumn = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onDateTap == null ? null : () { AppHaptics.light(); onDateTap!(); },
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hijriDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5.sp.clamp(11.5, 15.5), fontWeight: FontWeight.bold, color: accent),
                  ),
                  if (onDateTap != null) ...[
                    Gap(4.w),
                    Icon(Icons.calendar_month_outlined, size: 12.5.sp.clamp(11.5, 15.5), color: accent.withValues(alpha: 0.85)),
                  ],
                ],
              ),
              Gap(3.h),
              Text(
                gregorianDate,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5.sp.clamp(10.0, 13.5), fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.76)),
              ),
            ],
          ),
        ),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              locationChip,
              if (occasionTag != null) ...[Gap(5.5.h), occasionTag],
            ],
          ),
        ),
        Gap(8.w),
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topEnd,
            child: dateColumn,
          ),
        ),
      ],
    );
  }
}
