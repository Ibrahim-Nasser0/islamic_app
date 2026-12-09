import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '/../../../../core/theme/theme_cubit.dart';
import '/../../../../core/theme/typography.dart';
import '/../../../../core/utils/extensions.dart';
import '/../../../../core/utils/haptics.dart';
import '/../../../../core/widgets/widgets.dart';
import 'settings_hero_metric_tile.dart';
import 'settings_hero_painter.dart';

/// Informative Sanctuary overview card summarizing location, Athan, alerts, and readiness.
class SettingsHeroHeader extends StatelessWidget {
  final bool athanEnabled;
  final String locationName;
  final String muadhinName;
  final int activeAlertsCount;
  final bool isReliabilityOptimal;
  final VoidCallback? onFixPermissions;

  const SettingsHeroHeader({
    super.key,
    required this.athanEnabled,
    required this.locationName,
    this.muadhinName = '',
    this.activeAlertsCount = 0,
    this.isReliabilityOptimal = true,
    this.onFixPermissions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final athanValue = athanEnabled
        ? (muadhinName.isNotEmpty ? muadhinName : 'athan_active_label'.tr())
        : 'athan_silent_label'.tr();
    final alertsValue = 'hero_alerts_count'.tr(
      namedArgs: {'count': '$activeAlertsCount', 'total': '4'},
    );

    return BlocBuilder<ThemeCubit, ThemeMode>(
      buildWhen: (p, c) => p != c,
      builder: (context, _) {
        return RepaintBoundary(
          child: CustomPaint(
            painter: SettingsHeroPainter(goldColor: appColors.accentGold),
            child: Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    appColors.accentGold.withValues(alpha: 0.12),
                    theme.colorScheme.primary.withValues(alpha: 0.04),
                    theme.colorScheme.surface,
                  ],
                ),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: appColors.accentGold.withValues(alpha: 0.34),
                  width: 0.95,
                ),
                boxShadow: appColors.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      OctagonalIconFrame(
                        size: 46,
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
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                    height: 1.2,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: appColors.accentGold.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    'sanctuary_edition'.tr(),
                                    style: TextStyle(fontSize: 9.5.sp, fontWeight: FontWeight.bold, color: appColors.accentGold),
                                  ),
                                ),
                              ],
                            ),
                            Gap(2.h),
                            Text(
                              'sanctuary_motto'.tr(),
                              style: TextStyle(fontSize: 11.5.sp, color: appColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(12.h),
                  SettingsHeroMetricsGrid(
                    locationName: locationName,
                    athanEnabled: athanEnabled,
                    athanValue: athanValue,
                    alertsValue: alertsValue,
                    isReliabilityOptimal: isReliabilityOptimal,
                    onFixPermissions: onFixPermissions,
                  ),
                  if (!isReliabilityOptimal && onFixPermissions != null) ...[
                    Gap(10.h),
                    _HeroReliabilityWarning(
                      onTap: () {
                        AppHaptics.light();
                        onFixPermissions!();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroReliabilityWarning extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroReliabilityWarning({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final err = Theme.of(context).colorScheme.error;
    return Material(
      color: err.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 15.sp, color: err),
              Gap(8.w),
              Expanded(
                child: Text(
                  'lockscreen_status_warning'.tr(),
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: err),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 12.sp, color: err),
            ],
          ),
        ),
      ),
    );
  }
}
