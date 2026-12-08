import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'pre_adhan_tone_sheet.dart';

/// Expanded configuration strip rendered when Pre-Prayer Alerts are enabled.
class PrePrayerConfigRow extends StatelessWidget {
  final int offsetMinutes;
  final PreAdhanTone selectedTone;
  final ValueChanged<int> onOffsetChanged;
  final ValueChanged<PreAdhanTone> onToneChanged;

  const PrePrayerConfigRow({
    super.key,
    required this.offsetMinutes,
    required this.selectedTone,
    required this.onOffsetChanged,
    required this.onToneChanged,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    const offsets = [5, 10, 15];
    final idx = offsets.indexOf(offsetMinutes).clamp(0, 2);

    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: appColors.cardBorder, width: 0.75),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomSegmentedControl(
            options: [
              'pre_offset_5'.tr(),
              'pre_offset_10'.tr(),
              'pre_offset_15'.tr(),
            ],
            selectedIndex: idx,
            onValueChanged: (i) => onOffsetChanged(offsets[i]),
          ),
          Gap(10.h),
          InkWell(
            onTap: () {
              AppHaptics.light();
              showCustomBottomSheet(
                context: context,
                child: PreAdhanToneSheet(
                  selectedTone: selectedTone,
                  onSelected: onToneChanged,
                ),
              );
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
              child: Row(
                children: [
                  Icon(
                    Icons.music_note_rounded,
                    size: 18.sp,
                    color: appColors.accentGold,
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      'pre_adhan_tone_label'.tr(),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      selectedTone.titleKey.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: appColors.accentGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Gap(4.w),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12.sp,
                    color: appColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
