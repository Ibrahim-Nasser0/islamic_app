import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/routes/app_router.dart';
import '../../../../../core/routes/routes.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../../core/widgets/custom_filter_dropdown.dart';
import '../../../../seasonal/domain/entities/seasonal_entities.dart';
import '../../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../../seasonal/views/widgets/ramadan_audio_sheet.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';

/// Settings card for Worship Dashboard shortcut and Seasonal Ramadan/Eid preview mode.
class SettingsSeasonalCard extends StatelessWidget {
  final String currentPrefKey;
  final ValueChanged<String> onPrefChanged;
  final AudioReminderPrefs audioPrefs;
  final ValueChanged<AudioReminderPrefs>? onAudioPrefsChanged;

  const SettingsSeasonalCard({
    super.key,
    required this.currentPrefKey,
    required this.onPrefChanged,
    this.audioPrefs = const AudioReminderPrefs(),
    this.onAudioPrefsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final selectedPref = SeasonalModePreference.fromKey(currentPrefKey);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: appColors.cardBorder, width: 0.8),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          Material(
            type: MaterialType.transparency,
            child: ListTile(
              onTap: () {
                AppHaptics.light();
                AppRouter.navigateTo(context, Routes.worshipStats);
              },
              leading: Icon(
                FlutterIslamicIcons.solidSajadah,
                color: appColors.accentGold,
              ),
              title: Text(
                'worship_dashboard_title'.tr(),
                style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'settings_worship_stats_sub'.tr(),
                style: TextStyle(fontSize: 11.5.sp, color: appColors.textSecondary),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15.sp,
                color: appColors.textMuted,
              ),
            ),
          ),
          Divider(height: 1, color: appColors.cardBorder.withValues(alpha: 0.6)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Icon(Icons.brightness_3_rounded, color: appColors.accentGold, size: 20.sp),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'settings_seasonal_title'.tr(),
                        style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'settings_seasonal_sub'.tr(),
                        style: TextStyle(fontSize: 11.sp, color: appColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Gap(8.w),
                CustomFilterDropdown<SeasonalModePreference>(
                  selectedValue: selectedPref,
                  items: SeasonalModePreference.values
                      .map((p) => CustomFilterDropdownItem(value: p, label: p.labelKey.tr()))
                      .toList(),
                  onSelected: (p) {
                    onPrefChanged(p.key);
                    if (di.sl.isRegistered<SeasonalCubit>()) {
                      di.sl<SeasonalCubit>().setPreference(p);
                    }
                  },
                  trigger: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: appColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: appColors.cardBorder, width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedPref.labelKey.tr(),
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: appColors.textPrimary,
                          ),
                        ),
                        Gap(3.w),
                        Icon(Icons.keyboard_arrow_down_rounded, size: 15.sp),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onAudioPrefsChanged != null) ...[
            Divider(height: 1, color: appColors.cardBorder.withValues(alpha: 0.6)),
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                onTap: () {
                  AppHaptics.light();
                  showCustomBottomSheet(
                    context: context,
                    child: RamadanAudioSheet(
                      initialPrefs: audioPrefs,
                      onChanged: onAudioPrefsChanged!,
                    ),
                  );
                },
                leading: Icon(
                  Icons.notifications_active_outlined,
                  color: appColors.accentGold,
                  size: 20.sp,
                ),
                title: Text(
                  'ramadan_audio_entry_title'.tr(),
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'ramadan_audio_entry_sub'.tr(),
                  style: TextStyle(fontSize: 11.sp, color: appColors.textSecondary),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14.sp,
                  color: appColors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
