import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../theme/typography.dart';
import '../../../utils/extensions.dart';
import '../../islamic/rub_el_hizb_mark.dart';

/// Top calligraphic Bismillah ornament ribbon mirroring Noorak's web header.
class DesktopBismillahStrip extends StatelessWidget {
  const DesktopBismillahStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final gold = appColors.accentGold;

    return Container(
      height: 24,
      decoration: BoxDecoration(
        color: appColors.navCapsuleBg,
        border: Border(
          bottom: BorderSide(
            color: appColors.cardBorder.withValues(alpha: 0.65),
            width: 0.7,
          ),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          _FadingGoldRule(gold: gold, reverse: false),
          const Gap(10),
          RubElHizbMark(size: 7.5, color: gold.withValues(alpha: 0.75)),
          const Gap(10),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppTypography.quranFontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: gold,
              height: 1.2,
            ),
          ),
          const Gap(10),
          RubElHizbMark(size: 7.5, color: gold.withValues(alpha: 0.75)),
          const Gap(10),
          _FadingGoldRule(gold: gold, reverse: true),
          const Spacer(),
        ],
      ),
    );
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
