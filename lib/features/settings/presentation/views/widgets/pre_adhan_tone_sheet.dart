import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';

/// Modal sheet to pick & live-preview Pre-Adhan notification audio tones.
class PreAdhanToneSheet extends StatefulWidget {
  final PreAdhanTone selectedTone;
  final ValueChanged<PreAdhanTone> onSelected;

  const PreAdhanToneSheet({
    super.key,
    required this.selectedTone,
    required this.onSelected,
  });

  @override
  State<PreAdhanToneSheet> createState() => _PreAdhanToneSheetState();
}

class _PreAdhanToneSheetState extends State<PreAdhanToneSheet> {
  AudioPlayer? _player;
  late PreAdhanTone _current;
  PreAdhanTone? _playingTone;

  @override
  void initState() {
    super.initState();
    _current = widget.selectedTone;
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
            Gap(14.h),
            ...PreAdhanTone.values.map((tone) {
              final selected = tone == _current;
              final isPlaying = _playingTone == tone;
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Material(
                  color: selected
                      ? theme.colorScheme.primary.withValues(alpha: 0.08)
                      : theme.colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    side: BorderSide(
                      color: selected
                          ? theme.colorScheme.primary
                          : appColors.cardBorder,
                      width: selected ? 1.2 : 0.85,
                    ),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    onTap: () {
                      AppHaptics.selection();
                      setState(() => _current = tone);
                      _preview(tone);
                    },
                    title: Text(
                      tone.titleKey.tr(),
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: appColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      tone.subtitleKey.tr(),
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: appColors.textSecondary,
                      ),
                    ),
                    trailing: tone.previewAssetPath() == null
                        ? Icon(
                            Icons.vibration_rounded,
                            color: appColors.textMuted,
                          )
                        : IconButton(
                            onPressed: () => _preview(tone),
                            icon: Icon(
                              isPlaying
                                  ? Icons.stop_circle_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: appColors.accentGold,
                              size: 28.sp,
                            ),
                          ),
                  ),
                ),
              );
            }),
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
