import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../data/datasources/eid_and_qadr_catalog.dart';

/// Displays Laylat al-Qadr authentic Dua and an interactive Last 10 Nights checklist.
class RamadanLastTenTab extends StatelessWidget {
  final Set<String> checkedIds;
  final ValueChanged<String> onToggleItem;

  const RamadanLastTenTab({
    super.key,
    required this.checkedIds,
    required this.onToggleItem,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: appColors.quranPageBackground,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: appColors.accentGold.withValues(alpha: 0.45),
              width: 0.9,
            ),
            boxShadow: appColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ramadan_qadr_dua_title'.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: appColors.accentGold,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.copy_rounded, size: 18.sp, color: appColors.textMuted),
                    onPressed: () {
                      AppHaptics.light();
                      Clipboard.setData(
                        const ClipboardData(text: EidAndQadrCatalog.laylatulQadrDua),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('dua_copied'.tr())),
                      );
                    },
                  ),
                ],
              ),
              Gap(8.h),
              Text(
                EidAndQadrCatalog.laylatulQadrDua,
                textDirection: ui.TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppTypography.quranAyah.copyWith(
                  fontSize: 20.sp,
                  color: appColors.quranAyahText,
                  height: 1.8,
                ),
              ),
              Gap(8.h),
              Text(
                lang == 'ar'
                    ? EidAndQadrCatalog.laylatulQadrDuaRefAr
                    : EidAndQadrCatalog.laylatulQadrDuaRefEn,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.sp, color: appColors.textSecondary),
              ),
            ],
          ),
        ),
        Gap(16.h),
        Text(
          'ramadan_last_ten_checklist_title'.tr(),
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.bold,
            color: appColors.textPrimary,
          ),
        ),
        Gap(10.h),
        ...EidAndQadrCatalog.lastTenDevotions.map((item) {
          final checked = checkedIds.contains(item.id);
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Material(
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
                side: BorderSide(
                  color: checked
                      ? theme.colorScheme.primary.withValues(alpha: 0.45)
                      : appColors.cardBorder,
                  width: 0.85,
                ),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                onTap: () {
                  AppHaptics.selection();
                  onToggleItem(item.id);
                },
                leading: Icon(
                  checked
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: checked
                      ? theme.colorScheme.primary
                      : appColors.textMuted,
                ),
                title: Text(
                  item.titleFor(lang),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: appColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
