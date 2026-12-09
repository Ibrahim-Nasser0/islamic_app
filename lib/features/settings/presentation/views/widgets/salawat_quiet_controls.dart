import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../../core/widgets/custom_switcher_tile.dart';
import 'salawat_custom_interval_sheet.dart';

/// Quiet Hours Start/End pill controls + Custom Minutes bottom sheet for Salawat.
class SalawatQuietControls extends StatelessWidget {
  final bool enabled;
  final int startMinutes;
  final int endMinutes;
  final ValueChanged<bool> onToggleQuiet;
  final ValueChanged<int> onStartChanged;
  final ValueChanged<int> onEndChanged;

  const SalawatQuietControls({
    super.key,
    required this.enabled,
    required this.startMinutes,
    required this.endMinutes,
    required this.onToggleQuiet,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  static Future<int?> promptCustomMinutes(
    BuildContext context,
    int initialMinutes,
  ) {
    return showCustomBottomSheet<int>(
      context: context,
      child: SalawatCustomIntervalSheet(initialMinutes: initialMinutes),
    );
  }

  String _formatMin(int minOfDay) {
    final m = minOfDay % 1440;
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime(
    BuildContext context,
    int currentMinutes,
    ValueChanged<int> onPick,
  ) async {
    AppHaptics.light();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (currentMinutes ~/ 60) % 24,
        minute: currentMinutes % 60,
      ),
    );
    if (picked != null) onPick(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.bedtime_outlined,
              size: 16.sp,
              color: appColors.accentGold,
            ),
            Gap(8.w),
            Expanded(
              child: Text(
                'salawat_quiet_hours_title'.tr(),
                style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface),
              ),
            ),
            CustomSwitcherButton(
              value: enabled,
              activeColor: appColors.accentGold,
              onChanged: onToggleQuiet,
            ),
          ],
        ),
        if (enabled) ...[
          Gap(6.h),
          Row(
            children: [
              Expanded(
                child: _TimePill(
                  label: 'salawat_quiet_from'.tr(namedArgs: {'time': _formatMin(startMinutes)}),
                  onTap: () => _pickTime(context, startMinutes, onStartChanged),
                ),
              ),
              Gap(8.w),
              Expanded(
                child: _TimePill(
                  label: 'salawat_quiet_to'.tr(namedArgs: {'time': _formatMin(endMinutes)}),
                  onTap: () => _pickTime(context, endMinutes, onEndChanged),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TimePill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TimePill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: appColors.cardBorder, width: 0.75),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w700,
            color: appColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
