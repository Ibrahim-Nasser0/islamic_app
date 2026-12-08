import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_segmented_control.dart';
import '../../../../core/widgets/custom_switcher_tile.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';

/// Sheet configuring Ramadan Suhoor, Tarawih, Odd Nights Qiyam, and Eid Morning audio alerts.
class RamadanAudioSheet extends StatefulWidget {
  final AudioReminderPrefs initialPrefs;
  final ValueChanged<AudioReminderPrefs> onChanged;

  const RamadanAudioSheet({
    super.key,
    required this.initialPrefs,
    required this.onChanged,
  });

  @override
  State<RamadanAudioSheet> createState() => _RamadanAudioSheetState();
}

class _RamadanAudioSheetState extends State<RamadanAudioSheet> {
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
    const suhoorOpts = [30, 45, 60];
    const tarawihOpts = [15, 20, 30];

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 22.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  FlutterIslamicIcons.ramadan,
                  color: appColors.accentGold,
                  size: 20.sp,
                ),
                Gap(10.w),
                Expanded(
                  child: Text(
                    'ramadan_audio_sheet_title'.tr(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Gap(4.h),
            Text(
              'ramadan_audio_sheet_sub'.tr(),
              style: TextStyle(fontSize: 12.sp, color: appColors.textSecondary),
            ),
            Gap(12.h),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: appColors.cardBorder, width: 0.8),
              ),
              child: Column(
                children: [
                  CustomSwitcherTile(
                    title: 'ramadan_suhoor_alert_title'.tr(),
                    subtitle: 'ramadan_suhoor_alert_sub'.tr(
                      namedArgs: {'min': '${_prefs.ramadanSuhoorOffsetMin}'},
                    ),
                    icon: Icons.nights_stay_rounded,
                    iconColor: appColors.accentGold,
                    value: _prefs.ramadanSuhoorEnabled,
                    onChanged: (v) =>
                        _update(_prefs.copyWith(ramadanSuhoorEnabled: v)),
                  ),
                  if (_prefs.ramadanSuhoorEnabled)
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                      child: CustomSegmentedControl(
                        options: suhoorOpts
                            .map((m) => 'ramadan_min_before'.tr(namedArgs: {'min': '$m'}))
                            .toList(),
                        selectedIndex: suhoorOpts
                            .indexOf(_prefs.ramadanSuhoorOffsetMin)
                            .clamp(0, 2),
                        onValueChanged: (i) => _update(
                          _prefs.copyWith(ramadanSuhoorOffsetMin: suhoorOpts[i]),
                        ),
                      ),
                    ),
                  Divider(color: appColors.cardBorder, height: 1),
                  CustomSwitcherTile(
                    title: 'ramadan_tarawih_alert_title'.tr(),
                    subtitle: 'ramadan_tarawih_alert_sub'.tr(
                      namedArgs: {'min': '${_prefs.ramadanTarawihOffsetMin}'},
                    ),
                    icon: FlutterIslamicIcons.solidMosque,
                    iconColor: appColors.accentGold,
                    value: _prefs.ramadanTarawihEnabled,
                    onChanged: (v) =>
                        _update(_prefs.copyWith(ramadanTarawihEnabled: v)),
                  ),
                  if (_prefs.ramadanTarawihEnabled)
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                      child: CustomSegmentedControl(
                        options: tarawihOpts
                            .map((m) => 'ramadan_min_after'.tr(namedArgs: {'min': '$m'}))
                            .toList(),
                        selectedIndex: tarawihOpts
                            .indexOf(_prefs.ramadanTarawihOffsetMin)
                            .clamp(0, 2),
                        onValueChanged: (i) => _update(
                          _prefs.copyWith(
                            ramadanTarawihOffsetMin: tarawihOpts[i],
                          ),
                        ),
                      ),
                    ),
                  Divider(color: appColors.cardBorder, height: 1),
                  CustomSwitcherTile(
                    title: 'ramadan_qadr_alert_title'.tr(),
                    subtitle: 'ramadan_qadr_alert_sub'.tr(),
                    icon: Icons.auto_awesome_rounded,
                    iconColor: appColors.accentGold,
                    value: _prefs.ramadanQadrEnabled,
                    onChanged: (v) =>
                        _update(_prefs.copyWith(ramadanQadrEnabled: v)),
                  ),
                  Divider(color: appColors.cardBorder, height: 1),
                  CustomSwitcherTile(
                    title: 'eid_morning_alert_title'.tr(),
                    subtitle: 'eid_morning_alert_sub'.tr(),
                    icon: FlutterIslamicIcons.solidTakbir,
                    iconColor: appColors.accentGold,
                    value: _prefs.eidMorningTakbeerEnabled,
                    onChanged: (v) =>
                        _update(_prefs.copyWith(eidMorningTakbeerEnabled: v)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
