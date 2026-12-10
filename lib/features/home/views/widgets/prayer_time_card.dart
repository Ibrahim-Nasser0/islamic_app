import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/prayer_time_entry.dart';
import 'home_staggered_entry.dart';
import 'prayer_card_status_pill.dart';

/// Refined Sanctuary prayer card with soft medallion, top accent bar, and clear 4-state pill.
class PrayerTimeCard extends StatelessWidget {
  final PrayerTimeEntry prayer;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final bool isLogged;

  const PrayerTimeCard({
    super.key,
    required this.prayer,
    this.onTap,
    this.width,
    this.height,
    this.isLogged = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isNext = prayer.isNext;
    final isPast = prayer.isPast;
    final isSunrise = prayer.type == PrayerType.sunrise;
    final locale = context.locale.languageCode;
    final digits = DateFormat('h:mm', locale).format(prayer.time);
    final period = DateFormat('a', locale).format(prayer.time);
    final prayerName = locale == 'ar' ? prayer.nameAr : prayer.nameEn;
    final statusPill = PrayerCardStatusPill(
      status: prayer.status,
      isLogged: isLogged,
      isSunrise: isSunrise,
    );

    final mutedText = isPast && !isLogged;
    final cardColor = isNext
        ? null
        : (!isLogged && (isPast || isSunrise))
            ? appColors.surfaceSubtle.withValues(alpha: 0.78)
            : theme.colorScheme.surface;
    final borderColor = isNext
        ? appColors.accentGold.withValues(alpha: 0.65)
        : isLogged
            ? appColors.statusSuccess.withValues(alpha: 0.42)
            : isSunrise
                ? appColors.accentGold.withValues(alpha: 0.28)
                : (isPast ? appColors.cardBorder.withValues(alpha: 0.65) : appColors.cardBorder);
    final topBarColor = isNext ? AppColors.accentLight : (isLogged ? appColors.statusSuccess : null);
    final (medalBg, medalBorder, iconColor) = isNext
        ? (Colors.white.withValues(alpha: 0.14), AppColors.accentLight.withValues(alpha: 0.42), AppColors.accentLight)
        : isLogged
            ? (appColors.statusSuccess.withValues(alpha: 0.13), appColors.statusSuccess.withValues(alpha: 0.30), appColors.statusSuccess)
            : isSunrise
                ? (appColors.accentGold.withValues(alpha: 0.12), appColors.accentGold.withValues(alpha: 0.28), appColors.accentGold)
                : isPast
                    ? (appColors.surfaceSubtle, appColors.cardBorder, appColors.textMuted)
                    : (appColors.accentGold.withValues(alpha: 0.10), appColors.accentGold.withValues(alpha: 0.24), appColors.accentGold);

    final cardContent = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
      width: width ?? 98.w,
      constraints: BoxConstraints(minHeight: height ?? 116.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: isNext
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
              )
            : null,
        color: cardColor,
        border: Border.all(color: borderColor, width: isNext ? 1.1 : 0.85),
        boxShadow: isNext
            ? [BoxShadow(color: appColors.emeraldBevelBottom.withValues(alpha: 0.16), blurRadius: 10, offset: const Offset(0, 4))]
            : ((mutedText || isSunrise) ? null : appColors.cardShadow),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17.r),
        child: Stack(
          children: [
            if (topBarColor != null)
              Positioned(top: 0, left: 0, right: 0, child: Container(height: 2.5.h, color: topBarColor)),
            if (isNext)
              PositionedDirectional(
                top: -10.h,
                end: -10.w,
                child: ExcludeSemantics(
                  child: Opacity(opacity: 0.08, child: RubElHizbMark(size: 46.w, color: AppColors.accentLight)),
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 32.r,
                    height: 32.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: medalBg,
                      border: Border.all(color: medalBorder, width: 0.85),
                    ),
                    child: Icon(prayer.icon, size: 15.sp.clamp(14.0, 18.0), color: iconColor),
                  ),
                  Gap(7.h),
                  Text(
                    prayerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp.clamp(11.0, 14.5),
                      fontWeight: (isNext || isLogged) ? FontWeight.bold : FontWeight.w600,
                      color: isNext ? AppColors.quranPage : (mutedText ? appColors.textMuted : theme.colorScheme.onSurface),
                    ),
                  ),
                  Gap(2.h),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          digits,
                          style: TextStyle(
                            fontSize: (isNext ? 16.sp : 14.5.sp).clamp(13.5, 19.0),
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isNext ? AppColors.quranPage : (mutedText ? appColors.textMuted : theme.colorScheme.onSurface),
                          ),
                        ),
                        Gap(2.5.w),
                        Text(
                          period,
                          style: TextStyle(
                            fontSize: 9.5.sp.clamp(9.0, 12.0),
                            fontWeight: FontWeight.w600,
                            color: isNext ? AppColors.accentLight : appColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap(8.h),
                  statusPill,
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final semanticsLabel = 'prayer_card_semantics'.tr(
      namedArgs: {'name': prayerName, 'time': '$digits $period', 'status': statusPill.resolveLabel()},
    );
    if (isSunrise || onTap == null) {
      return Semantics(label: semanticsLabel, child: cardContent);
    }

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: TactilePressScale(
        builder: (context, onHighlight) => Material(
          color: Colors.transparent,
          child: InkWell(
            onHighlightChanged: onHighlight,
            onTap: () {
              AppHaptics.selection();
              onTap!();
            },
            borderRadius: BorderRadius.circular(18.r),
            child: cardContent,
          ),
        ),
      ),
    );
  }
}
