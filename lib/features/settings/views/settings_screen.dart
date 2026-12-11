import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_bottom_sheet.dart';
import '../../notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../notifications/presentation/widgets/permissions_checklist_sheet.dart';
import '../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../presentation/cubit/settings_cubit.dart';
import '../presentation/cubit/settings_state.dart';
import '../presentation/views/widgets/location_selector_sheet.dart';
import '../presentation/views/widgets/muadhin_selector_sheet.dart';
import '../presentation/views/widgets/settings_about_card.dart';
import '../presentation/views/widgets/settings_appearance_card.dart';
import '../presentation/views/widgets/settings_desktop_card.dart';
import '../presentation/views/widgets/settings_hero_header.dart';
import '../presentation/views/widgets/settings_worship_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsCubit _settingsCubit;
  late final PermissionReadinessCubit _permCubit;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _settingsCubit = di.sl<SettingsCubit>()..refreshReliability();
    _permCubit = di.sl<PermissionReadinessCubit>()..refresh();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _settingsCubit.refreshReliability();
        _permCubit.refresh();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _settingsCubit.close();
    _permCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _permCubit),
        BlocProvider.value(value: di.sl<DailyWirdCubit>()..loadWird()),
        if (di.sl.isRegistered<WindowsDesktopCubit>())
          BlocProvider.value(value: di.sl<WindowsDesktopCubit>()),
      ],
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'settings'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (p, c) => p != c,
        builder: (context, state) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsHeroHeader(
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
                        final c = context.read<SettingsCubit>();
                        if (isMan) {
                          c.setManualLocation(lat: lat, lng: lng, nameAr: ar, nameEn: en);
                        } else {
                          c.resetToGps(lat: lat, lng: lng, nameAr: ar, nameEn: en);
                        }
                      },
                    ),
                  ),
                  onMuadhinTap: state.athanSound
                      ? () => showCustomBottomSheet(
                            context: context,
                            child: MuadhinSelectorSheet(
                              selectedId: state.selectedMuadhin.id,
                              onSelect: context.read<SettingsCubit>().setMuadhinVoice,
                            ),
                          )
                      : null,
                  onFixPermissions: () => PermissionsChecklistSheet.show(
                    context,
                    context.read<PermissionReadinessCubit>(),
                    onUpdated: context.read<SettingsCubit>().refreshReliability,
                  ),
                ),
                Gap(16.h),

                if (Platform.isWindows &&
                    di.sl.isRegistered<WindowsDesktopCubit>()) ...[
                  _buildSectionTitle('win_desktop_section'.tr(), appColors),
                  Gap(10.h),
                  const SettingsDesktopCard(),
                  Gap(18.h),
                ],
                _buildSectionTitle('worship_and_alerts'.tr(), appColors),
                Gap(10.h),
                SettingsWorshipSection(state: state, isAr: isAr),
                Gap(18.h),

                _buildSectionTitle('atmosphere_and_language'.tr(), appColors),
                Gap(10.h),
                const SettingsAppearanceCard(),
                Gap(18.h),

                _buildSectionTitle('good_deeds_and_sharing'.tr(), appColors),
                Gap(10.h),
                const SettingsAboutCard(),
                Gap(24.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, dynamic appColors) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 3.5.w, height: 14.h,
            decoration: BoxDecoration(color: appColors.accentGold, borderRadius: BorderRadius.circular(2.r)),
          ),
          Gap(8.w),
          Text(title, style: AppTypography.h4.copyWith(fontSize: 13.sp, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
