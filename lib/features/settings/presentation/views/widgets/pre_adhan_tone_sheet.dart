import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';
import 'pre_adhan_tone_tile.dart';

/// Unified modal sheet to configure Pre-Adhan timing (5/10/15m) & live audio tone.
class PreAdhanToneSheet extends StatefulWidget {
  final PreAdhanTone selectedTone;
  final ValueChanged<PreAdhanTone> onSelected;
  final int? offsetMinutes;
  final ValueChanged<int>? onOffsetChanged;

  const PreAdhanToneSheet({
    super.key,
    required this.selectedTone,
    required this.onSelected,
    this.offsetMinutes,
    this.onOffsetChanged,
  });

  @override
  State<PreAdhanToneSheet> createState() => _PreAdhanToneSheetState();
}

class _PreAdhanToneSheetState extends State<PreAdhanToneSheet> {
  static const List<int> _offsets = [5, 10, 15];

  AudioPlayer? _player;
  late PreAdhanTone _current;
  late int _offset;
  PreAdhanTone? _playingTone;

  @override
  void initState() {
    super.initState();
    _current = widget.selectedTone;
    _offset = widget.offsetMinutes ?? 5;
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final created = AudioPlayer();
    created.onPlayerStateChanged.listen((s) {
      if (mounted && s != PlayerState.playing) {
        setState(() => _playingTone = null);
      }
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

  Future<void> _preview(PreAdhanTone tone) async {
    final path = tone.previewAssetPath('fajr');
    if (path == null) {
      await _player?.stop();
      if (mounted) setState(() => _playingTone = null);
      return;
    }
    final player = _ensurePlayer();
    if (_playingTone == tone) {
      AppHaptics.light();
      await player.stop();
      if (mounted) setState(() => _playingTone = null);
      return;
    }
    AppHaptics.selection();
    try {
      await player.stop();
      await player.play(AssetSource(path));
      if (mounted) setState(() => _playingTone = tone);
    } catch (e) {
      debugPrint('[PreAdhanToneSheet] Audio preview failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final offsetIdx = _offsets.indexOf(_offset).clamp(0, 2);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'pre_adhan_tone_sheet_title'.tr(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Gap(4.h),
            Text(
              'pre_adhan_tone_sheet_sub'.tr(),
              style: TextStyle(fontSize: 12.sp, color: appColors.textSecondary),
            ),
            if (widget.onOffsetChanged != null) ...[
              Gap(12.h),
              CustomSegmentedControl(
                options: [
                  'pre_offset_5'.tr(),
                  'pre_offset_10'.tr(),
                  'pre_offset_15'.tr(),
                ],
                selectedIndex: offsetIdx,
                onValueChanged: (i) {
                  setState(() => _offset = _offsets[i]);
                  widget.onOffsetChanged!(_offsets[i]);
                },
              ),
            ],
            Gap(14.h),
            ...PreAdhanTone.values.map(
              (tone) => PreAdhanToneTile(
                tone: tone,
                selected: tone == _current,
                isPlaying: _playingTone == tone,
                onSelect: () {
                  AppHaptics.selection();
                  setState(() => _current = tone);
                  _preview(tone);
                },
                onPreview: () => _preview(tone),
              ),
            ),
            Gap(4.h),
            Text(
              'pre_adhan_credit_footer'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5.sp, color: appColors.textMuted),
            ),
            Gap(14.h),
            CustomButton(
              text: 'confirm_selection'.tr(),
              height: 46.h,
              borderRadius: 14,
              onPressed: () {
                AppHaptics.medium();
                _player?.stop();
                widget.onSelected(_current);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
