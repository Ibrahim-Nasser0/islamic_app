import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/routes/app_router.dart';
import '../../../../../core/routes/routes.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/widgets.dart';

/// Sleek horizontal Desktop utility bar with pointer-hover feedback for Qibla, Mosques, Stats, & Tasbeeh.
class HomeDesktopQuickBar extends StatelessWidget {
  final ResponsiveSpec spec;

  const HomeDesktopQuickBar({super.key, required this.spec});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (title: 'qibla'.tr(), icon: FlutterIslamicIcons.solidQibla, route: Routes.qibla),
      (title: 'mosques'.tr(), icon: FlutterIslamicIcons.locationMosque, route: Routes.mosques),
      (title: 'prayer_log_short'.tr(), icon: FlutterIslamicIcons.solidSajadah, route: Routes.worshipStats),
      (title: 'tasbeeh'.tr(), icon: FlutterIslamicIcons.solidTasbih, route: Routes.tasbeeh),
    ];

    return Row(
      children: List.generate(actions.length, (i) {
        final act = actions[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: i < actions.length - 1 ? 12 : 0),
            child: _DesktopQuickPill(
              title: act.title,
              icon: act.icon,
              onTap: () {
                AppHaptics.light();
                AppRouter.navigateTo(context, act.route);
              },
            ),
          ),
        );
      }),
    );
  }
}

class _DesktopQuickPill extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _DesktopQuickPill({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_DesktopQuickPill> createState() => _DesktopQuickPillState();
}

class _DesktopQuickPillState extends State<_DesktopQuickPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        label: widget.title,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: _hovered
                    ? appColors.navActivePillBg.withValues(alpha: 0.65)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _hovered
                      ? appColors.accentGold.withValues(alpha: 0.55)
                      : appColors.cardBorder,
                  width: _hovered ? 1.05 : 0.85,
                ),
                boxShadow: appColors.cardShadow,
              ),
              child: Row(
                children: [
                  OctagonalIconFrame(
                    size: 34,
                    active: _hovered,
                    child: Icon(
                      widget.icon,
                      size: 16,
                      color: appColors.accentGold,
                    ),
                  ),
                  const Gap(11),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _hovered
                            ? appColors.accentGold
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const Gap(6),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: _hovered ? appColors.accentGold : appColors.textMuted,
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
