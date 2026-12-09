import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../domain/entities/audio_reminder_prefs.dart';

/// Selectable tone card item with audio preview action inside [PreAdhanToneSheet].
class PreAdhanToneTile extends StatelessWidget {
  final PreAdhanTone tone;
  final bool selected;
  final bool isPlaying;
  final VoidCallback onSelect;
  final VoidCallback onPreview;

  const PreAdhanToneTile({
    super.key,
    required this.tone,
    required this.selected,
    required this.isPlaying,
    required this.onSelect,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: selected
            ? theme.colorScheme.primary.withValues(alpha: 0.08)
            : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(
            color: selected ? theme.colorScheme.primary : appColors.cardBorder,
            width: selected ? 1.2 : 0.85,
          ),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          onTap: onSelect,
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
            style: TextStyle(fontSize: 11.5.sp, color: appColors.textSecondary),
          ),
          trailing: tone.previewAssetPath() == null
              ? Icon(Icons.vibration_rounded, color: appColors.textMuted)
              : IconButton(
                  onPressed: onPreview,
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
  }
}
