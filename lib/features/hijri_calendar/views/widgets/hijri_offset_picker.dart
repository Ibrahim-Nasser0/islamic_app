import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_filter_dropdown.dart';

/// Moon-sighting day adjustment selector (-4..+4 days) using unified CustomFilterDropdown.
class HijriOffsetPicker extends StatelessWidget {
  final int currentOffset;
  final ValueChanged<int> onChanged;

  const HijriOffsetPicker({
    super.key,
    required this.currentOffset,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    const offsets = [-4, -3, -2, -1, 0, 1, 2, 3, 4];

    final items = offsets
        .map(
          (val) => CustomFilterDropdownItem<int>(
            value: val,
            label: _formatLabel(val),
            icon: val == 0
                ? Icons.brightness_3_outlined
                : Icons.auto_awesome_outlined,
          ),
        )
        .toList();

    return CustomFilterDropdown<int>(
      selectedValue: currentOffset,
      items: items,
      onSelected: onChanged,
      trigger: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: currentOffset == 0
                ? appColors.cardBorder
                : appColors.accentGold.withValues(alpha: 0.45),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.brightness_3_rounded,
              size: 14.sp,
              color: appColors.accentGold,
            ),
            Gap(5.w),
            Text(
              _formatLabel(currentOffset),
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: appColors.textPrimary,
              ),
            ),
            Gap(3.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15.sp,
              color: appColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _formatLabel(int offset) {
    if (offset == 0) return 'hijri_offset_zero'.tr();
    final sign = offset > 0 ? '+$offset' : '$offset';
    return 'hijri_offset_value'.tr(namedArgs: {'days': sign});
  }
}
