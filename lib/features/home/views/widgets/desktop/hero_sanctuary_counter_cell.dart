import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/haptics.dart';

/// Translucent interactive metric cell used inside [HeroDesktopSanctuaryPanel].
class HeroSanctuaryCounterCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? badge;
  final String? subCaption;
  final Widget? trailingInline;
  final Color accent;
  final bool highlight;
  final VoidCallback? onTap;
  final bool useSelectionHaptic;

  const HeroSanctuaryCounterCell({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
    this.subCaption,
    this.trailingInline,
    required this.accent,
    this.highlight = false,
    this.onTap,
    this.useSelectionHaptic = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8.5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: accent),
              const Gap(4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.80)),
                ),
              ),
            ],
          ),
          const Gap(4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: highlight ? accent : Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (badge != null) ...[
                  const Gap(4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: accent.withValues(alpha: 0.45), width: 0.65),
                    ),
                    child: Text(badge!, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: accent)),
                  ),
                ],
                ?trailingInline,
              ],
            ),
          ),
          if (subCaption != null) ...[
            const Gap(2),
            Text(
              subCaption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.64),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          useSelectionHaptic ? AppHaptics.selection() : AppHaptics.light();
          onTap!();
        },
        borderRadius: BorderRadius.circular(13),
        child: content,
      ),
    );
  }
}
