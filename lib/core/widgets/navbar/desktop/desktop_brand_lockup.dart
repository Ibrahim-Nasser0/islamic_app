import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../config/app_config.dart';
import '../../../responsive/responsive_spec.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';
import '../../islamic/desktop_beta_badge.dart';
import '../../islamic/octagonal_icon_frame.dart';

/// Interactive Noorak brand crest & typography adapting across Desktop tiers (`sm`..`xxl`).
class DesktopBrandLockup extends StatefulWidget {
  final IconData crestIcon;
  final ResponsiveSpec spec;
  final bool isOnHome;
  final VoidCallback? onTapHome;

  const DesktopBrandLockup({
    super.key,
    required this.crestIcon,
    required this.spec,
    required this.isOnHome,
    this.onTapHome,
  });

  @override
  State<DesktopBrandLockup> createState() => _DesktopBrandLockupState();
}

class _DesktopBrandLockupState extends State<DesktopBrandLockup> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final width = widget.spec.width;
    final showTitle = width >= 940;
    final showTagline = widget.spec.isDesktop &&
        widget.spec.tier.index >= ResponsiveSizeTier.lg.index;
    final maxTaglineW = widget.spec.tierValue<double>(
      sm: 0,
      lg: 170,
      xl: 225,
      xxl: 250,
    );
    final canNavigate = !widget.isOnHome && widget.onTapHome != null;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: (_hovered && canNavigate)
            ? appColors.surfaceSubtle.withValues(alpha: 0.7)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OctagonalIconFrame(
            size: 36,
            active: true,
            child: Icon(
              widget.crestIcon,
              size: 16.5,
              color: appColors.accentGold,
            ),
          ),
          if (showTitle) ...[
            const Gap(10),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'app_name'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: appColors.textPrimary,
                            height: 1.12,
                          ),
                        ),
                      ),
                      if (AppConfig.isDesktopPlatform()) ...[
                        const Gap(6),
                        const DesktopBetaBadge(compact: true),
                      ],
                    ],
                  ),
                  if (showTagline)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxTaglineW),
                      child: Text(
                        'splash_tagline'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: appColors.textMuted,
                          height: 1.22,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (!canNavigate) return content;

    return Semantics(
      button: true,
      label: 'nav_return_home_tooltip'.tr(),
      child: Tooltip(
        message: 'nav_return_home_tooltip'.tr(),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.selection();
              widget.onTapHome?.call();
            },
            child: content,
          ),
        ),
      ),
    );
  }
}
