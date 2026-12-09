import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../../core/widgets/custom_switcher_tile.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'salawat_interval_sound_row.dart';
import 'salawat_quiet_controls.dart';
import 'salawat_settings_sheet.dart';
import 'settings_configurable_switcher_row.dart';

/// Card configuring recurring "Salli ala Muhammad" reminders (inline or via focused BottomSheet).
class SettingsSalawatCard extends StatelessWidget {
  final AudioReminderPrefs prefs;
  final ValueChanged<AudioReminderPrefs> onChanged;
  final bool useBottomSheet;

  const SettingsSalawatCard({
    super.key,
    required this.prefs,
    required this.onChanged,
    this.useBottomSheet = false,
  });

  String _intervalText(int min) {
    if (min >= 60 && min % 60 == 0) {
      final h = min ~/ 60;
      return h == 1
          ? 'salawat_hour_one'.tr()
          : 'salawat_hours_label'.tr(namedArgs: {'h': '$h'});
    }
    return 'salawat_min_label'.tr(namedArgs: {'min': '$min'});
  }

  String _fmtMin(int m) =>
      '${((m % 1440) ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  String _summarySubtitle() {
    if (!prefs.salawatEnabled) return 'salawat_subtitle'.tr();
    final interval = _intervalText(prefs.salawatIntervalMinutes);
    if (prefs.salawatQuietEnabled) {
      return 'settings_salawat_summary_quiet'.tr(namedArgs: {
        'interval': interval,
        'from': _fmtMin(prefs.salawatQuietStartMinutes),
        'to': _fmtMin(prefs.salawatQuietEndMinutes),
      });
    }
    return 'settings_salawat_summary'.tr(namedArgs: {
      'interval': interval,
      'sound': prefs.salawatSoundMode.titleKey.tr(),
    });
  }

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
      child: useBottomSheet
          ? SettingsConfigurableSwitcherRow(
              title: 'salawat_title'.tr(),
              subtitle: _summarySubtitle(),
              icon: prefs.salawatEnabled
                  ? FlutterIslamicIcons.solidMohammad
                  : FlutterIslamicIcons.mohammad,
              value: prefs.salawatEnabled,
              activeSwitchIcon: FlutterIslamicIcons.solidMohammad,
              inactiveSwitchIcon: FlutterIslamicIcons.mohammad,
              onChanged: (v) => onChanged(prefs.copyWith(salawatEnabled: v)),
              onConfigure: () => showCustomBottomSheet(
                context: context,
                child: SalawatSettingsSheet(
                  initialPrefs: prefs,
                  onChanged: onChanged,
                ),
              ),
            )
          : _buildInlineFallback(theme, appColors),
    );
  }

  Widget _buildInlineFallback(ThemeData theme, AppThemeColors appColors) {
    return Column(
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
    );
  }
}
