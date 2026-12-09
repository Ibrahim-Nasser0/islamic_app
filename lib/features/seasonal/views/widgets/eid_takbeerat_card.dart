import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/datasources/eid_and_qadr_catalog.dart';

/// Displays authentic Eid Takbeerat in Arabic Amiri calligraphy with copy and tap counter.
class EidTakbeeratCard extends StatelessWidget {
  final int count;
  final VoidCallback onIncrement;
  final VoidCallback onReset;
  final Widget? playerSlot;

  const EidTakbeeratCard({
    super.key,
    required this.count,
    required this.onIncrement,
    required this.onReset,
    this.playerSlot,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: appColors.quranPageBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: appColors.accentGold.withValues(alpha: 0.4),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'eid_takbeerat_title'.tr(),
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                    color: appColors.accentGold,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18.sp,
                  color: appColors.textMuted,
                ),
                onPressed: () {
                  AppHaptics.light();
                  Clipboard.setData(
                    const ClipboardData(
                      text: EidAndQadrCatalog.eidTakbeeratArabic,
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('eid_takbeer_copied'.tr())),
                  );
                },
              ),
            ],
          ),
          Gap(8.h),
          if (playerSlot != null) ...[
            playerSlot!,
            Gap(12.h),
          ],
          Text(
            EidAndQadrCatalog.eidTakbeeratArabic,
            textDirection: ui.TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTypography.quranAyah.copyWith(
              fontSize: 18.5.sp,
              color: appColors.quranAyahText,
              height: 1.85,
            ),
          ),
          Gap(14.h),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'eid_takbeer_counter_btn'.tr(
                    namedArgs: {'count': '$count'},
                  ),
                  height: 44.h,
                  borderRadius: 14,
                  onPressed: () {
                    AppHaptics.selection();
                    onIncrement();
                  },
                ),
              ),
              if (count > 0) ...[
                Gap(8.w),
                IconButton(
                  tooltip: 'reset_tooltip'.tr(),
                  onPressed: () {
                    AppHaptics.light();
                    onReset();
                  },
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: appColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
