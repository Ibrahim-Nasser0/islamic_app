import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/typography.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../../../notifications/presentation/widgets/permissions_checklist_sheet.dart';
import '../../cubit/settings_cubit.dart';
import '../../cubit/settings_state.dart';
import 'location_selector_sheet.dart';
import 'muadhin_selector_sheet.dart';
import 'settings_hero_header.dart';

/// Shared hero header slot binding [SettingsHeroHeader] to [SettingsCubit] & bottom sheets.
class SettingsHeroSlot extends StatelessWidget {
  final SettingsState state;
  final bool isAr;

  const SettingsHeroSlot({
    super.key,
    required this.state,
    required this.isAr,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return SettingsHeroHeader(
      athanEnabled: state.athanSound,
      locationName: state.getDisplayLocation(isAr),
      muadhinName: state.selectedMuadhin.nameKey.tr(),
      activeAlertsCount: (state.prayerNotification ? 1 : 0) +
          (state.prePrayerNotification ? 1 : 0) +
          (state.azkarNotification ? 1 : 0) +
          (state.audioPrefs.salawatEnabled ? 1 : 0),
      isReliabilityOptimal: state.isReliabilityOptimal,
      onLocationTap: () => showCustomBottomSheet(
        context: context,
        child: LocationSelectorSheet(
          currentLocationName: state.getDisplayLocation(isAr),
          isManual: state.isManualLocation,
          onLocationSelected: (ar, en, isMan, lat, lng) {
            if (isMan) {
              cubit.setManualLocation(lat: lat, lng: lng, nameAr: ar, nameEn: en);
            } else {
              cubit.resetToGps(lat: lat, lng: lng, nameAr: ar, nameEn: en);
            }
          },
        ),
      ),
      onMuadhinTap: state.athanSound
          ? () => showCustomBottomSheet(
                context: context,
                child: MuadhinSelectorSheet(
                  selectedId: state.selectedMuadhin.id,
                  onSelect: cubit.setMuadhinVoice,
                ),
              )
          : null,
      onFixPermissions: () => PermissionsChecklistSheet.show(
        context,
        context.read<PermissionReadinessCubit>(),
        onUpdated: cubit.refreshReliability,
      ),
    );
  }
}

/// Shared gold-bar section heading used across Mobile, Tablet, and Desktop Settings layouts.
class SettingsSectionHeading extends StatelessWidget {
  final String title;

  const SettingsSectionHeading({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 3.5.w,
            height: 14.h,
            decoration: BoxDecoration(
              color: appColors.accentGold,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Gap(8.w),
          Text(
            title,
            style: AppTypography.h4.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
