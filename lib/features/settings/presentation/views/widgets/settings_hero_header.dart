import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '/../../../../core/theme/theme_cubit.dart';
import '/../../../../core/theme/typography.dart';
import '/../../../../core/utils/extensions.dart';
import '/../../../../core/widgets/widgets.dart';
import 'settings_hero_metrics_grid.dart';
import 'settings_hero_painter.dart';

/// Celestial Sanctuary overview card summarizing location, Athan, alerts, and readiness.
class SettingsHeroHeader extends StatelessWidget {
  final bool athanEnabled;
  final String locationName;
  final String muadhinName;
  final int activeAlertsCount;
  final bool isReliabilityOptimal;
  final VoidCallback? onLocationTap;
  final VoidCallback? onMuadhinTap;
  final VoidCallback? onFixPermissions;

  const SettingsHeroHeader({
    super.key,
    required this.athanEnabled,
    required this.locationName,
    this.muadhinName = '',
    this.activeAlertsCount = 0,
    this.isReliabilityOptimal = true,
    this.onLocationTap,
    this.onMuadhinTap,
    this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final dir = Directionality.of(context);
    final athanValue = athanEnabled
        ? (muadhinName.isNotEmpty ? muadhinName : 'athan_active_label'.tr())
        : 'athan_silent_label'.tr();
    final alertsValue = 'hero_alerts_count'.tr(
      namedArgs: {'count': '$activeAlertsCount', 'total': '4'},
    );
    final deepStop =
        Color.lerp(appColors.emeraldBevelBottom, Colors.black, 0.28) ??
            appColors.emeraldBevelBottom;

    return BlocBuilder<ThemeCubit, ThemeMode>(
      buildWhen: (p, c) => p != c,
      builder: (context, _) {
        return RepaintBoundary(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.r),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  appColors.emeraldBevelTop,
                  appColors.emeraldBevelBottom,
                  deepStop,
                ],
              ),
              border: Border.all(color: appColors.accentGold.withValues(alpha: 0.42), width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: appColors.emeraldBevelBottom.withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21.r),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: SettingsHeroPainter(goldColor: appColors.accentGold, textDirection: dir),
                      ),
                    ),
                  ),
                  ManuscriptCorners(color: appColors.accentGold.withValues(alpha: 0.42)),
                  Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            OctagonalIconFrame(
                              size: 48,
                              active: true,
                              child: Icon(
                                FlutterIslamicIcons.crescentMoon,
                                color: appColors.accentGold,
                                size: 22.sp,
                              ),
                            ),
                            Gap(12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8.w,
                                    runSpacing: 4.h,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'app_name'.tr(),
                                        style: AppTypography.quranAyah.copyWith(
                                          fontSize: 19.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          height: 1.2,
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.5.h),
                                        decoration: BoxDecoration(
                                          color: appColors.accentGold.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(999.r),
                                          border: Border.all(
                                            color: appColors.accentGold.withValues(alpha: 0.45),
                                            width: 0.7,
                                          ),
                                        ),
                                        child: Text(
                                          'sanctuary_edition'.tr(),
                                          style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.bold, color: appColors.accentGold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Gap(3.h),
                                  Text(
                                    'sanctuary_motto'.tr(),
                                    style: TextStyle(fontSize: 11.5.sp, color: Colors.white.withValues(alpha: 0.78)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Gap(12.h),
                        Container(
                          height: 0.8,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                appColors.accentGold.withValues(alpha: 0.48),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Gap(12.h),
                        SettingsHeroMetricsGrid(
                          locationName: locationName,
                          athanEnabled: athanEnabled,
                          athanValue: athanValue,
                          alertsValue: alertsValue,
                          isReliabilityOptimal: isReliabilityOptimal,
                          onLocationTap: onLocationTap,
                          onMuadhinTap: onMuadhinTap,
                          onFixPermissions: onFixPermissions,
                        ),
                        if (!isReliabilityOptimal && onFixPermissions != null) ...[
                          Gap(10.h),
                          SettingsHeroReliabilityBanner(onTap: onFixPermissions!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
