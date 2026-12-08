import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/custom_switcher_tile.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'salawat_interval_sound_row.dart';
import 'salawat_quiet_controls.dart';

/// Card configuring recurring "Salli ala Muhammad" reminders, Quiet Hours, and sound.
class SettingsSalawatCard extends StatelessWidget {
  final AudioReminderPrefs prefs;
  final ValueChanged<AudioReminderPrefs> onChanged;

  const SettingsSalawatCard({
    super.key,
    required this.prefs,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: appColors.cardBorder, width: 0.8),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          CustomSwitcherTile(
            title: 'salawat_title'.tr(),
            subtitle: 'salawat_subtitle'.tr(),
            icon: FlutterIslamicIcons.solidMohammad,
            iconColor: appColors.accentGold,
            value: prefs.salawatEnabled,
            activeSwitchIcon: FlutterIslamicIcons.solidMohammad,
            inactiveSwitchIcon: FlutterIslamicIcons.mohammad,
            onChanged: (v) => onChanged(prefs.copyWith(salawatEnabled: v)),
          ),
          if (prefs.salawatEnabled) ...[
            Divider(color: appColors.cardBorder, height: 1),
            Padding(
              padding: EdgeInsets.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SalawatIntervalSoundRow(prefs: prefs, onChanged: onChanged),
                  Gap(10.h),
                  SalawatQuietControls(
                    enabled: prefs.salawatQuietEnabled,
                    startMinutes: prefs.salawatQuietStartMinutes,
                    endMinutes: prefs.salawatQuietEndMinutes,
                    onToggleQuiet: (v) =>
                        onChanged(prefs.copyWith(salawatQuietEnabled: v)),
                    onStartChanged: (m) =>
                        onChanged(prefs.copyWith(salawatQuietStartMinutes: m)),
                    onEndChanged: (m) =>
                        onChanged(prefs.copyWith(salawatQuietEndMinutes: m)),
                  ),
                  Gap(8.h),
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
                        value: prefs.salawatQuickActionEnabled,
                        activeColor: appColors.accentGold,
                        onChanged: (v) => onChanged(
                          prefs.copyWith(salawatQuickActionEnabled: v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
