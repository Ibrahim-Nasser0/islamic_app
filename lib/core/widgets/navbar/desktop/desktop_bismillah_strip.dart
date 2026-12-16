import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:window_manager/window_manager.dart';

import '../../../theme/typography.dart';
import '../../../utils/extensions.dart';
import '../../islamic/rub_el_hizb_mark.dart';

/// Top calligraphic Bismillah ornament ribbon mirroring Noorak's web header,
/// doubling as a dedicated Windows titlebar drag zone when [enableWindowDrag] is true.
class DesktopBismillahStrip extends StatelessWidget {
  final bool enableWindowDrag;

  const DesktopBismillahStrip({super.key, this.enableWindowDrag = false});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final gold = appColors.accentGold;

    final strip = Container(
      height: 22,
      decoration: BoxDecoration(
        color: appColors.navCapsuleBg,
        border: Border(
          bottom: BorderSide(
            color: appColors.cardBorder.withValues(alpha: 0.60),
            width: 0.7,
          ),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          _FadingGoldRule(gold: gold, reverse: false),
          const Gap(10),
          RubElHizbMark(size: 7.0, color: gold.withValues(alpha: 0.75)),
          const Gap(10),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppTypography.quranFontFamily,
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: gold,
              height: 1.15,
            ),
          ),
          const Gap(10),
          RubElHizbMark(size: 7.0, color: gold.withValues(alpha: 0.75)),
          const Gap(10),
          _FadingGoldRule(gold: gold, reverse: true),
          const Spacer(),
        ],
      ),
    );

    return enableWindowDrag ? DragToMoveArea(child: strip) : strip;
  }
}

class _FadingGoldRule extends StatelessWidget {
  final Color gold;
  final bool reverse;

  const _FadingGoldRule({required this.gold, required this.reverse});

  @override
  Widget build(BuildContext context) {
    final colors = reverse
        ? [gold.withValues(alpha: 0.36), Colors.transparent]
        : [Colors.transparent, gold.withValues(alpha: 0.36)];

    return Container(
      width: 56,
      height: 0.9,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
      ),
    );
  }
}
