import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import 'home_staggered_entry.dart';

/// Refined classic Sanctuary quick actions bar for Qibla, Mosques, Prayer Log, and Tasbeeh.
/// Adapts between a 4-column Row and a 2x2 Grid on narrow viewports or high text scale.
class HomeQuickActionsBar extends StatelessWidget {
  const HomeQuickActionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final actions = [
      (title: 'qibla'.tr(), icon: FlutterIslamicIcons.solidQibla, route: Routes.qibla),
      (title: 'mosques'.tr(), icon: FlutterIslamicIcons.locationMosque, route: Routes.mosques),
      (title: 'prayer_log_short'.tr(), icon: FlutterIslamicIcons.solidSajadah, route: Routes.worshipStats),
      (title: 'tasbeeh'.tr(), icon: FlutterIslamicIcons.solidTasbih, route: Routes.tasbeeh),
    ];

    Widget buildCard(({String title, IconData icon, String route}) act) {
      return _QuickActionCard(
        title: act.title,
        icon: act.icon,
        onTap: () {
          AppHaptics.light();
          AppRouter.navigateTo(context, act.route);
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoByTwo = constraints.maxWidth < 310 || textScale >= 1.22;
        if (useTwoByTwo) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: buildCard(actions[0])),
                  Gap(8.w),
                  Expanded(child: buildCard(actions[1])),
                ],
              ),
              Gap(8.h),
              Row(
                children: [
                  Expanded(child: buildCard(actions[2])),
                  Gap(8.w),
                  Expanded(child: buildCard(actions[3])),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(actions.length, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: i < actions.length - 1 ? 8.w : 0,
                ),
                child: buildCard(actions[i]),
              ),
            );
          }),
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: title,
      child: TactilePressScale(
        builder: (context, onHighlight) => Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onHighlightChanged: onHighlight,
            borderRadius: BorderRadius.circular(17.r),
            child: Container(
              constraints: BoxConstraints(minHeight: 78.h),
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 11.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(17.r),
                border: Border.all(
                  color: appColors.cardBorder,
                  width: 0.9,
                ),
                boxShadow: appColors.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OctagonalIconFrame(
                    size: 38,
                    child: Icon(
                      icon,
                      size: 18.sp.clamp(16.0, 22.0),
                      color: appColors.accentGold,
                    ),
                  ),
                  Gap(7.h),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.sp.clamp(11.0, 14.5),
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
