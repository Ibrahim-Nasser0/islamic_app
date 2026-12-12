import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../features/home/views/widgets/home_staggered_entry.dart';
import '../../../utils/extensions.dart';

/// Subtle bordered utility squircle pill for Theme and Language switches in Desktop Top Navbar.
class DesktopUtilityPill extends StatelessWidget {
  final IconData icon;
  final String? label;
  final String tooltip;
  final VoidCallback onTap;

  const DesktopUtilityPill({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            hoverColor: appColors.accentGold.withValues(alpha: 0.08),
            onTap: onTap,
            child: Container(
              height: 34,
              padding: EdgeInsets.symmetric(horizontal: label == null ? 9 : 10),
              decoration: BoxDecoration(
                color: appColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: appColors.cardBorder, width: 0.9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: appColors.accentGold),
                  if (label != null) ...[
                    const Gap(5),
                    Text(
                      label!,
                      style: TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w700,
                        color: appColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary semantic emerald bevel Settings button for Desktop Top Navbar.
class DesktopSettingsEmeraldPill extends StatelessWidget {
  final String label;
  final bool iconOnly;
  final VoidCallback onTap;

  const DesktopSettingsEmeraldPill({
    super.key,
    required this.label,
    required this.iconOnly,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final fg = theme.colorScheme.onPrimary;

    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: TactilePressScale(
          builder: (_, onHighlight) => Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onHighlightChanged: onHighlight,
              onTap: onTap,
              child: Container(
                height: 34,
                padding: EdgeInsets.symmetric(horizontal: iconOnly ? 10 : 12.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      appColors.emeraldBevelTop,
                      appColors.emeraldBevelBottom,
                    ],
                  ),
                  border: Border.all(
                    color: appColors.accentGold.withValues(alpha: 0.52),
                    width: 0.9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.settings_rounded,
                      size: 15.5,
                      color: appColors.accentGold,
                    ),
                    if (!iconOnly) ...[
                      const Gap(6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
