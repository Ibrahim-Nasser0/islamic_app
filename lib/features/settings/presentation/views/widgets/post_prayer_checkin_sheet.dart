import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'post_prayer_delay_picker.dart';
import 'post_prayer_preview_card.dart';
import 'settings_icon_badge.dart';

/// Flagship Sanctuary BottomSheet configuring post-prayer check-in delay, snooze, & sound.
class PostPrayerCheckinSheet extends StatefulWidget {
  final AudioReminderPrefs prefs;
  final ValueChanged<AudioReminderPrefs> onChanged;

  const PostPrayerCheckinSheet({
    super.key,
    required this.prefs,
    required this.onChanged,
  });

  @override
  State<PostPrayerCheckinSheet> createState() => _PostPrayerCheckinSheetState();
}

class _PostPrayerCheckinSheetState extends State<PostPrayerCheckinSheet> {
  static const List<int> _snoozePresets = [10, 15, 20];
  late AudioReminderPrefs _current;

  @override
  void initState() {
    super.initState();
    _current = widget.prefs;
  }

  void _update(AudioReminderPrefs next) {
    setState(() => _current = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final snoozeIdx = _snoozePresets.indexOf(_current.postPrayerSnoozeMinutes);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SettingsIconBadge(icon: Icons.task_alt_rounded),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'post_prayer_sheet_title'.tr(),
                        style: TextStyle(
                          fontSize: 16.sp.clamp(14.5, 19.0),
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Gap(2.h),
                      Text(
                        'post_prayer_sheet_subtitle'.tr(),
                        style: TextStyle(
                          fontSize: 11.5.sp.clamp(10.5, 14.0),
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Gap(14.h),
            PostPrayerPreviewCard(
              delayMinutes: _current.postPrayerDelayMinutes,
              isSilent: _current.postPrayerSilent,
            ),
            Gap(16.h),
            PostPrayerDelayPicker(
              delayMinutes: _current.postPrayerDelayMinutes,
              onDelayChanged: (m) => _update(_current.copyWith(postPrayerDelayMinutes: m)),
            ),
            Gap(14.h),
            Divider(color: appColors.cardBorder, height: 1),
            Gap(12.h),
            Text(
              'post_prayer_snooze_label'.tr(),
              style: TextStyle(fontSize: 12.5.sp.clamp(11.5, 15.0), fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            Gap(8.h),
            CustomSegmentedControl(
              height: 40.h,
              options: _snoozePresets.map((m) => 'post_prayer_min_unit'.tr(namedArgs: {'min': '$m'})).toList(),
              selectedIndex: snoozeIdx < 0 ? 1 : snoozeIdx,
              onValueChanged: (idx) => _update(_current.copyWith(postPrayerSnoozeMinutes: _snoozePresets[idx])),
            ),
            Gap(12.h),
            Text(
              'post_prayer_sound_label'.tr(),
              style: TextStyle(fontSize: 12.5.sp.clamp(11.5, 15.0), fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            Gap(8.h),
            CustomSegmentedControl(
              height: 40.h,
              options: ['post_prayer_sound_chime'.tr(), 'post_prayer_sound_silent'.tr()],
              selectedIndex: _current.postPrayerSilent ? 1 : 0,
              onValueChanged: (idx) => _update(_current.copyWith(postPrayerSilent: idx == 1)),
            ),
            Gap(16.h),
            CustomButton(
              text: 'ok'.tr(),
              height: 46.h,
              borderRadius: 14,
              gradient: LinearGradient(colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom]),
              borderColor: appColors.accentGold.withValues(alpha: 0.45),
              borderWidth: 0.9,
              textColor: AppColors.quranPage,
              onPressed: () {
                AppHaptics.medium();
                Navigator.pop(context);
              },
            ).buttonAnimation(),
          ],
        ),
      ),
    );
  }
}
