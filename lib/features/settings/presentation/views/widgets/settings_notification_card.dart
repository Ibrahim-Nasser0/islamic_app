import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/widgets/custom_bottom_sheet.dart';
import 'package:islamic_app/core/widgets/custom_switcher_tile.dart';

import '../../../domain/entities/audio_reminder_prefs.dart';
import '../../models/muadhin_option.dart';
import 'muadhin_selector_sheet.dart';
import 'post_prayer_checkin_sheet.dart';
import 'pre_adhan_tone_sheet.dart';
import 'settings_configurable_switcher_row.dart';

/// Card managing prayer, pre-prayer (sheet), azkar, and Athan/Muadhin (sheet) settings.
class SettingsNotificationCard extends StatelessWidget {
  final bool prayerNotification;
  final bool prePrayerNotification;
  final bool azkarNotification;
  final bool athanSound;
  final MuadhinOption selectedMuadhin;
  final int prePrayerOffsetMinutes;
  final PreAdhanTone prePrayerTone;
  final AudioReminderPrefs audioPrefs;
  final ValueChanged<bool> onPrayerChanged;
  final ValueChanged<bool> onPrePrayerChanged;
  final ValueChanged<bool> onAzkarChanged;
  final ValueChanged<bool> onAthanChanged;
  final ValueChanged<MuadhinOption> onMuadhinChanged;
  final ValueChanged<int> onPrePrayerOffsetChanged;
  final ValueChanged<PreAdhanTone> onPrePrayerToneChanged;
  final ValueChanged<AudioReminderPrefs>? onPostPrayerChanged;

  const SettingsNotificationCard({
    super.key,
    required this.prayerNotification,
    required this.prePrayerNotification,
    required this.azkarNotification,
    required this.athanSound,
    required this.selectedMuadhin,
    this.prePrayerOffsetMinutes = 5,
    this.prePrayerTone = PreAdhanTone.prayerVoice,
    this.audioPrefs = const AudioReminderPrefs(),
    required this.onPrayerChanged,
    required this.onPrePrayerChanged,
    required this.onAzkarChanged,
    required this.onAthanChanged,
    required this.onMuadhinChanged,
    required this.onPrePrayerOffsetChanged,
    required this.onPrePrayerToneChanged,
    this.onPostPrayerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    final prePrayerSubtitle = prePrayerNotification
        ? 'settings_pre_prayer_summary'.tr(namedArgs: {
            'min': '$prePrayerOffsetMinutes',
            'tone': prePrayerTone.titleKey.tr(),
          })
        : 'pre_prayer_notification_desc'.tr();

    final athanSubtitle = athanSound
        ? '${selectedMuadhin.nameKey.tr()} (${selectedMuadhin.location.tr()})'
        : 'athan_audio_desc'.tr();

    final postOn = audioPrefs.postPrayerCheckinEnabled;
    final postSubtitle = postOn
        ? 'post_prayer_checkin_summary'.tr(namedArgs: {
            'min': '${audioPrefs.postPrayerDelayMinutes}',
            'sound': (audioPrefs.postPrayerSilent
                    ? 'post_prayer_sound_silent'
                    : 'post_prayer_sound_chime')
                .tr(),
          })
        : 'post_prayer_checkin_desc'.tr();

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
            title: 'prayer_notifications'.tr(),
            subtitle: 'prayer_notifications_desc'.tr(),
            icon: prayerNotification
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            iconColor: appColors.accentGold,
            value: prayerNotification,
            activeSwitchIcon: Icons.notifications_active_rounded,
            inactiveSwitchIcon: Icons.notifications_off_rounded,
            onChanged: onPrayerChanged,
          ),
          Divider(color: appColors.cardBorder, height: 1),
          SettingsConfigurableSwitcherRow(
            title: 'pre_prayer_notification'.tr(),
            subtitle: prePrayerSubtitle,
            icon: prePrayerNotification
                ? Icons.hourglass_bottom_rounded
                : Icons.hourglass_disabled_rounded,
            value: prePrayerNotification,
            activeSwitchIcon: Icons.hourglass_bottom_rounded,
            inactiveSwitchIcon: Icons.hourglass_disabled_rounded,
            onChanged: onPrePrayerChanged,
            onConfigure: () => showCustomBottomSheet(
              context: context,
              child: PreAdhanToneSheet(
                selectedTone: prePrayerTone,
                onSelected: onPrePrayerToneChanged,
                offsetMinutes: prePrayerOffsetMinutes,
                onOffsetChanged: onPrePrayerOffsetChanged,
              ),
            ),
          ),
          Divider(color: appColors.cardBorder, height: 1),
          SettingsConfigurableSwitcherRow(
            title: 'post_prayer_checkin_title'.tr(),
            subtitle: postSubtitle,
            icon: postOn ? Icons.task_alt_rounded : Icons.check_circle_outline_rounded,
            value: postOn,
            activeSwitchIcon: Icons.task_alt_rounded,
            inactiveSwitchIcon: Icons.check_circle_outline_rounded,
            onChanged: (v) => onPostPrayerChanged?.call(
              audioPrefs.copyWith(postPrayerCheckinEnabled: v),
            ),
            onConfigure: () => showCustomBottomSheet(
              context: context,
              child: PostPrayerCheckinSheet(
                prefs: audioPrefs,
                onChanged: (next) => onPostPrayerChanged?.call(next),
              ),
            ),
          ),
          Divider(color: appColors.cardBorder, height: 1),
          CustomSwitcherTile(
            title: 'daily_azkar_notifications'.tr(),
            subtitle: 'daily_azkar_notifications_desc'.tr(),
            icon: azkarNotification
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: appColors.accentGold,
            value: azkarNotification,
            activeSwitchIcon: Icons.favorite_rounded,
            inactiveSwitchIcon: Icons.favorite_border_rounded,
            onChanged: onAzkarChanged,
          ),
          Divider(color: appColors.cardBorder, height: 1),
          SettingsConfigurableSwitcherRow(
            title: 'athan_audio'.tr(),
            subtitle: athanSubtitle,
            icon: athanSound
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            value: athanSound,
            activeSwitchIcon: Icons.volume_up_rounded,
            inactiveSwitchIcon: Icons.volume_off_rounded,
            onChanged: onAthanChanged,
            onConfigure: () => showCustomBottomSheet(
              context: context,
              child: MuadhinSelectorSheet(
                selectedId: selectedMuadhin.id,
                onSelect: onMuadhinChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
