import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../domain/entities/hadith_item.dart';
import 'widgets/hadith_benefit_card.dart';
import 'widgets/hadith_content_card.dart';
import 'widgets/hadith_strength_meter_card.dart';

class HadithDetailScreen extends StatelessWidget {
  final HadithItem hadith;

  const HadithDetailScreen({super.key, required this.hadith});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'hadith_number_title'.tr(namedArgs: {'number': '${hadith.number}'}),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          IconButton(
            icon: Icon(
              Icons.copy_rounded,
              color: appColors.accentGold,
              size: 20.sp,
            ),
            tooltip: 'copy_hadith_tooltip'.tr(),
            onPressed: () => _copyHadith(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTitleCard(context),
            Gap(14.h),
            HadithStrengthMeterCard(hadith: hadith),
            Gap(16.h),
            HadithContentCard(hadith: hadith),
            Gap(16.h),
            _buildNarratorCard(context),
            if (hadith.benefit != null) ...[
              Gap(16.h),
              HadithBenefitCard(benefit: hadith.benefit!),
            ],
          ],
        ),
      ),
    );
  }

  void _copyHadith(BuildContext context) {
    AppHaptics.light();
    final fullText =
        '«${hadith.arabicText}»\n\n[ ${hadith.narrator} - ${hadith.reference} ]';
    Clipboard.setData(ClipboardData(text: fullText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('hadith_copied'.tr()),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildTitleCard(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: appColors.badgeBackground,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Icon(
            FlutterIslamicIcons.mohammad,
            color: appColors.accentGold,
            size: 24.sp,
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hadith.title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (hadith.chapter != null) ...[
                  Gap(4.h),
                  Text(
                    hadith.chapter!,
                    style: TextStyle(fontSize: 12.sp, color: appColors.accentGold, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarratorCard(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: appColors.cardBorder, width: 0.6),
      ),
      child: Row(
        children: [
          Icon(
            Icons.record_voice_over_rounded,
            color: appColors.accentGold,
            size: 18.sp,
          ),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hadith.narrator,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Gap(2.h),
                Text(
                  hadith.reference,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: appColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
