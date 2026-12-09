import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../../core/services/native/permission_readiness_cubit.dart';
import '../../../../../core/widgets/permissions_checklist_sheet.dart';
import '../../cubit/settings_cubit.dart';
import '../../cubit/settings_state.dart';
import 'settings_location_card.dart';
import 'settings_lockscreen_card.dart';
import 'settings_notification_card.dart';
import 'settings_salawat_card.dart';
import 'settings_seasonal_card.dart';
import 'settings_wird_card.dart';

/// Modular Section 1 for SettingsScreen keeping SettingsScreen strictly <= 200 lines.
class SettingsWorshipSection extends StatelessWidget {
  final SettingsState state;
  final bool isAr;

  const SettingsWorshipSection({
    super.key,
    required this.state,
    required this.isAr,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final p = state.audioPrefs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsLocationCard(
          currentLocationName: state.getDisplayLocation(isAr),
          isManual: state.isManualLocation,
          onLocationChanged: (nameAr, nameEn, isManual, lat, lng) {
            if (isManual) {
              cubit.setManualLocation(
                lat: lat,
                lng: lng,
                nameAr: nameAr,
                nameEn: nameEn,
              );
            } else {
              cubit.resetToGps(
                lat: lat,
                lng: lng,
                nameAr: nameAr,
                nameEn: nameEn,
              );
            }
          },
        ),
        Gap(10.h),
        SettingsNotificationCard(
          prayerNotification: state.prayerNotification,
          prePrayerNotification: state.prePrayerNotification,
          azkarNotification: state.azkarNotification,
          athanSound: state.athanSound,
          selectedMuadhin: state.selectedMuadhin,
          prePrayerOffsetMinutes: p.prePrayerOffsetMinutes,
          prePrayerTone: p.prePrayerTone,
          onPrayerChanged: cubit.setPrayerNotification,
          onPrePrayerChanged: cubit.setPrePrayerNotification,
          onAzkarChanged: cubit.setAzkarNotification,
          onAthanChanged: cubit.setAthanSound,
          onMuadhinChanged: cubit.setMuadhinVoice,
          onPrePrayerOffsetChanged: (m) => cubit.updateAudioPrefs(
            p.copyWith(prePrayerOffsetMinutes: m),
            reschedulePrayers: true,
          ),
          onPrePrayerToneChanged: (t) => cubit.updateAudioPrefs(
            p.copyWith(prePrayerTone: t),
            reschedulePrayers: true,
          ),
        ),
        Gap(10.h),
        SettingsSalawatCard(
          prefs: p,
          useBottomSheet: true,
          onChanged: (next) => cubit.updateAudioPrefs(next, syncSalawat: true),
        ),
        Gap(10.h),
        SettingsLockscreenCard(
          adhanLockscreen: state.adhanLockscreen,
          isReliabilityOptimal: state.isReliabilityOptimal,
          onLockscreenChanged: cubit.setAdhanLockscreen,
          onPreviewAdhan: cubit.previewNativeAdhan,
          onPreviewAzkar: cubit.previewNativeAzkar,
          onFixPermissions: () => PermissionsChecklistSheet.show(
            context,
            context.read<PermissionReadinessCubit>(),
            onUpdated: cubit.refreshReliability,
          ),
        ),
        Gap(10.h),
        const SettingsWirdCard(),
        Gap(10.h),
        SettingsSeasonalCard(
          currentPrefKey: state.seasonalModePreference,
          onPrefChanged: cubit.setSeasonalModePreference,
          audioPrefs: p,
          onAudioPrefsChanged: (next) => cubit.updateAudioPrefs(
            next,
            syncSeasonal: true,
          ),
        ),
      ],
    );
  }
}
