import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../utils/extensions.dart';
import 'gold_hairline_divider.dart';
import 'manuscript_corners.dart';
import 'rub_el_hizb_mark.dart';

/// Unified Illuminated Manuscript editorial card shared across Daily Hadith & Current-Time Azkar.
class SanctuaryEditorialCard extends StatelessWidget {
  final String title;
  final Widget? leading;
  final String? badgeText;
  final String? secondaryBadgeText;
  final Widget? headerTrailing;
  final double? topProgress;
  final bool isSuccessAccent;
  final Widget body;
  final Widget? footerLeading;
  final String? footerCtaLabel;
  final VoidCallback? onFooterCtaTap;
  final VoidCallback? onCardTap;
  final EdgeInsetsGeometry? bodyPadding;

  const SanctuaryEditorialCard({
    super.key,
    required this.title,
    this.leading,
    this.badgeText,
    this.secondaryBadgeText,
    this.headerTrailing,
    this.topProgress,
    this.isSuccessAccent = false,
    required this.body,
    this.footerLeading,
    this.footerCtaLabel,
    this.onFooterCtaTap,
    this.onCardTap,
    this.bodyPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final accent = isSuccessAccent ? appColors.statusSuccess : appColors.accentGold;
    final outerRadius = BorderRadius.circular(20.r);
    final innerRadius = BorderRadius.circular(19.r);
    final hasFooter = footerLeading != null || (footerCtaLabel?.isNotEmpty ?? false);

    final innerContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (topProgress != null)
          LinearProgressIndicator(
            value: topProgress!.clamp(0.0, 1.0),
            minHeight: 2.8.h,
            backgroundColor: appColors.cardBorder.withValues(alpha: 0.30),
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        _buildHeader(appColors, accent),
        const GoldHairlineDivider(),
        Padding(padding: bodyPadding ?? EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h), child: body),
        if (hasFooter) ...[
          Divider(height: 1, thickness: 0.7, color: appColors.cardBorder.withValues(alpha: 0.65)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            child: Row(
              children: [
                Expanded(child: footerLeading ?? const SizedBox.shrink()),
                if (footerCtaLabel != null && footerCtaLabel!.isNotEmpty) ...[
                  Gap(8.w),
                  _FooterCta(label: footerCtaLabel!, accent: accent, onTap: onFooterCtaTap),
                ],
              ],
            ),
          ),
        ],
      ],
    );

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: outerRadius,
            border: Border.all(color: accent.withValues(alpha: isSuccessAccent ? 0.44 : 0.38), width: 0.9),
            boxShadow: appColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: onCardTap == null
                ? innerContent
                : Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: onCardTap, borderRadius: innerRadius, child: innerContent),
                  ),
          ),
        ),
        const ManuscriptCorners(inset: 7, length: 10),
      ],
    );
  }

  Widget _buildHeader(AppThemeColors appColors, Color accent) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 10.h, headerTrailing != null ? 8.w : 14.w, 10.h),
      color: accent.withValues(alpha: 0.07),
      child: Row(
        children: [
          leading ?? RubElHizbMark(size: 14.w.clamp(12.0, 17.0), color: accent),
          Gap(8.w.clamp(6.0, 10.0)),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.5.sp.clamp(12.5, 16.5), fontWeight: FontWeight.bold, color: accent),
            ),
          ),
          if (secondaryBadgeText != null && secondaryBadgeText!.isNotEmpty) ...[
            Gap(6.w),
            _pill(secondaryBadgeText!, accent.withValues(alpha: 0.12), accent.withValues(alpha: 0.28), accent),
          ],
          if (badgeText != null && badgeText!.isNotEmpty) ...[
            Gap(6.w),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 145.w),
              child: _pill(badgeText!, appColors.badgeBackground, accent.withValues(alpha: 0.30), accent),
            ),
          ],
          if (headerTrailing != null) ...[Gap(4.w), headerTrailing!],
        ],
      ),
    );
  }

  Widget _pill(String text, Color bg, Color border, Color fg) => Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w.clamp(6.0, 10.0), vertical: 3.h),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999.r), border: Border.all(color: border, width: 0.75)),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10.sp.clamp(9.5, 12.5), fontWeight: FontWeight.w700, color: fg, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      );
}

class _FooterCta extends StatelessWidget {
  final String label;
  final Color accent;
  final VoidCallback? onTap;
  const _FooterCta({required this.label, required this.accent, this.onTap});

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 11.5.sp.clamp(10.5, 14.0), fontWeight: FontWeight.w700, color: accent)),
            Gap(3.w),
            Icon(Icons.arrow_forward_ios_rounded, size: 11.sp.clamp(10.0, 14.0), color: accent),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: label,
      child: Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10.r), child: row)),
    );
  }
}
