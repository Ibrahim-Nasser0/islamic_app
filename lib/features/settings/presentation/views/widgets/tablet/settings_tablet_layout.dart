import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/di/injection_container.dart' as di;
import '../../../../../../core/responsive/responsive.dart';
import '../../../../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../cubit/settings_state.dart';
import '../settings_about_card.dart';
import '../settings_appearance_card.dart';
import '../settings_desktop_card.dart';
import '../settings_shared_slots.dart';
import '../settings_worship_section.dart';

/// Tablet (600 – 1023 dp) balanced Settings layout centered inside [ResponsiveContentFrame].
class SettingsTabletLayout extends StatelessWidget {
  final SettingsState state;
  final bool isAr;
  final ResponsiveSpec spec;

  const SettingsTabletLayout({
    super.key,
    required this.state,
    required this.isAr,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.sectionGap;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsHeroSlot(state: state, isAr: isAr),
            Gap(gap),
            if (Platform.isWindows &&
                di.sl.isRegistered<WindowsDesktopCubit>()) ...[
              SettingsSectionHeading(title: 'win_desktop_section'.tr()),
              Gap(10.h),
              const SettingsDesktopCard(),
              Gap(gap),
            ],
            SettingsSectionHeading(title: 'worship_and_alerts'.tr()),
            Gap(10.h),
            SettingsWorshipSection(state: state, isAr: isAr),
            Gap(gap),
            SettingsSectionHeading(title: 'atmosphere_and_language'.tr()),
            Gap(10.h),
            const SettingsAppearanceCard(),
            Gap(gap),
            SettingsSectionHeading(title: 'good_deeds_and_sharing'.tr()),
            Gap(10.h),
            const SettingsAboutCard(),
            Gap(24.h),
          ],
        ),
      ),
    );
  }
}
