import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_switcher_button.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'salawat_interval_sound_row.dart';
import 'salawat_quiet_controls.dart';
import 'settings_icon_badge.dart';

/// Unified modal sheet to configure Salawat reminder interval, voice, Quiet Hours & quick action.
class SalawatSettingsSheet extends StatefulWidget {
  final AudioReminderPrefs initialPrefs;
  final ValueChanged<AudioReminderPrefs> onChanged;

  const SalawatSettingsSheet({
    super.key,
    required this.initialPrefs,
    required this.onChanged,
  });

  @override
  State<SalawatSettingsSheet> createState() => _SalawatSettingsSheetState();
}

class _SalawatSettingsSheetState extends State<SalawatSettingsSheet> {
  late AudioReminderPrefs _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.initialPrefs;
  }

  void _update(AudioReminderPrefs next) {
    setState(() => _prefs = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SettingsIconBadge(icon: FlutterIslamicIcons.solidMohammad),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'salawat_title'.tr(),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Gap(2.h),
                      Text(
                        'salawat_subtitle'.tr(),
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Gap(16.h),
            SalawatIntervalSoundRow(prefs: _prefs, onChanged: _update),
            Gap(14.h),
            Divider(color: appColors.cardBorder, height: 1),
            Gap(12.h),
            SalawatQuietControls(
              enabled: _prefs.salawatQuietEnabled,
              startMinutes: _prefs.salawatQuietStartMinutes,
              endMinutes: _prefs.salawatQuietEndMinutes,
              onToggleQuiet: (v) =>
                  _update(_prefs.copyWith(salawatQuietEnabled: v)),
              onStartChanged: (m) =>
                  _update(_prefs.copyWith(salawatQuietStartMinutes: m)),
              onEndChanged: (m) =>
                  _update(_prefs.copyWith(salawatQuietEndMinutes: m)),
            ),
            Gap(12.h),
            Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 16.sp,
                  color: appColors.accentGold,
                ),
                Gap(8.w),
                Expanded(
                  child: Text(
                    'salawat_quick_action_label'.tr(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                CustomSwitcherButton(
                  value: _prefs.salawatQuickActionEnabled,
                  activeColor: appColors.accentGold,
                  onChanged: (v) =>
                      _update(_prefs.copyWith(salawatQuickActionEnabled: v)),
                ),
              ],
            ),
            Gap(16.h),
            CustomButton(
              text: 'ok'.tr(),
              height: 46.h,
              borderRadius: 14,
              onPressed: () {
                AppHaptics.medium();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
