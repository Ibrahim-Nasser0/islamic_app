import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_filter_dropdown.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'salawat_quiet_controls.dart';

/// Repeat interval dropdown (including custom minutes) & sound selector with preview.
class SalawatIntervalSoundRow extends StatefulWidget {
  final AudioReminderPrefs prefs;
  final ValueChanged<AudioReminderPrefs> onChanged;

  const SalawatIntervalSoundRow({
    super.key,
    required this.prefs,
    required this.onChanged,
  });

  @override
  State<SalawatIntervalSoundRow> createState() =>
      _SalawatIntervalSoundRowState();
}

class _SalawatIntervalSoundRowState extends State<SalawatIntervalSoundRow> {
  AudioPlayer? _player;
  bool _playingPreview = false;

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final created = AudioPlayer();
    created.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playingPreview = s == PlayerState.playing);
    });
    _player = created;
    return created;
  }

  @override
  void dispose() {
    final p = _player;
    if (p != null) {
      p.stop();
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _togglePreview() async {
    final path = widget.prefs.salawatSoundMode.assetPath;
    if (path == null) return;
    final player = _ensurePlayer();
    if (_playingPreview) {
      AppHaptics.light();
      await player.stop();
      return;
    }
    AppHaptics.selection();
    try {
      await player.stop();
      await player.play(AssetSource(path));
    } catch (e) {
      debugPrint('[SalawatIntervalSoundRow] Preview failed: $e');
    }
  }

  String _intervalLabel(int min) {
    if (min < 60) return 'salawat_min_label'.tr(namedArgs: {'min': '$min'});
    if (min % 60 == 0) {
      final h = min ~/ 60;
      return h == 1
          ? 'salawat_hour_one'.tr()
          : 'salawat_hours_label'.tr(namedArgs: {'h': '$h'});
    }
    return 'salawat_min_label'.tr(namedArgs: {'min': '$min'});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final p = widget.prefs;
    const presets = [15, 30, 60, 120, 240];
    final dropdownVal = presets.contains(p.salawatIntervalMinutes)
        ? p.salawatIntervalMinutes
        : -1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'salawat_interval_label'.tr(),
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            CustomFilterDropdown<int>(
              selectedValue: dropdownVal,
              items: [
                ...presets.map(
                  (m) => CustomFilterDropdownItem(
                    value: m,
                    label: _intervalLabel(m),
                  ),
                ),
                CustomFilterDropdownItem(
                  value: -1,
                  label: 'salawat_interval_custom'.tr(),
                ),
              ],
              onSelected: (val) async {
                if (val == -1) {
                  final chosen = await SalawatQuietControls.promptCustomMinutes(
                    context,
                    p.salawatIntervalMinutes,
                  );
                  if (chosen != null) {
                    widget.onChanged(p.copyWith(salawatIntervalMinutes: chosen));
                  }
                } else {
                  widget.onChanged(p.copyWith(salawatIntervalMinutes: val));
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
                      _intervalLabel(p.salawatIntervalMinutes),
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: appColors.accentGold,
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16.sp,
                      color: appColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Gap(10.h),
        Row(
          children: [
            Expanded(
              child: CustomSegmentedControl(
                options: SalawatSoundMode.values
                    .map((m) => m.titleKey.tr())
                    .toList(),
                selectedIndex:
                    SalawatSoundMode.values.indexOf(p.salawatSoundMode),
                onValueChanged: (i) => widget.onChanged(
                  p.copyWith(salawatSoundMode: SalawatSoundMode.values[i]),
                ),
              ),
            ),
            if (p.salawatSoundMode != SalawatSoundMode.silent) ...[
              Gap(6.w),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _togglePreview,
                icon: Icon(
                  _playingPreview
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  color: appColors.accentGold,
                  size: 26.sp,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
