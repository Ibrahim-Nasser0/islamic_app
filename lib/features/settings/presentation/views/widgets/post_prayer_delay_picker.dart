import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/widgets.dart';

/// Balanced 5-preset single-row delay selector with collapsible +/-5 stepper & direct numeric input.
class PostPrayerDelayPicker extends StatefulWidget {
  final int delayMinutes;
  final ValueChanged<int> onDelayChanged;

  const PostPrayerDelayPicker({super.key, required this.delayMinutes, required this.onDelayChanged});

  @override
  State<PostPrayerDelayPicker> createState() => _PostPrayerDelayPickerState();
}

class _PostPrayerDelayPickerState extends State<PostPrayerDelayPicker> {
  static const List<int> _presets = [15, 20, 30, 45, 60];
  late final TextEditingController _controller = TextEditingController(text: '${widget.delayMinutes}');
  bool _editingCustom = false;

  @override
  void didUpdateWidget(covariant PostPrayerDelayPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.delayMinutes != widget.delayMinutes && !_editingCustom) {
      _controller.text = '${widget.delayMinutes}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int minutes, {bool closeEditor = false}) {
    final clamped = minutes.clamp(5, 120);
    AppHaptics.selection();
    _controller.text = '$clamped';
    if (closeEditor) setState(() => _editingCustom = false);
    if (clamped != widget.delayMinutes) widget.onDelayChanged(clamped);
  }

  void _applyTyped() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed != null) {
      _select(parsed, closeEditor: true);
    } else {
      setState(() => _editingCustom = false);
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final anim = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'post_prayer_delay_label'.tr(),
          style: TextStyle(fontSize: 12.5.sp.clamp(11.5, 15.0), fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
        ),
        Gap(8.h),
        Row(
          children: List.generate(_presets.length, (i) => _presetTile(_presets[i], i < _presets.length - 1, theme, appColors, anim)),
        ),
        Gap(8.h),
        if (_editingCustom) _customInputRow() else _stepperBar(context, appColors),
      ],
    );
  }

  Widget _presetTile(int min, bool hasGap, ThemeData theme, AppThemeColors appColors, Duration anim) {
    final selected = widget.delayMinutes == min;
    return Expanded(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: hasGap ? 6.w : 0),
        child: InkWell(
          onTap: () => _select(min, closeEditor: true),
          borderRadius: BorderRadius.circular(11.r),
          child: AnimatedContainer(
            duration: anim,
            height: 40.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11.r),
              gradient: selected ? LinearGradient(colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom]) : null,
              color: selected ? null : appColors.surfaceSubtle,
              border: Border.all(color: selected ? appColors.accentGold.withValues(alpha: 0.6) : appColors.cardBorder, width: 0.9),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'post_prayer_min_unit'.tr(namedArgs: {'min': '$min'}),
                style: TextStyle(
                  fontSize: 12.sp.clamp(11.0, 14.5),
                  fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  color: selected ? AppColors.quranPage : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _customInputRow() => Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: _controller,
              hint: 'post_prayer_custom_hint'.tr(),
              keyboardType: TextInputType.number,
              prefixIcon: Icon(Icons.timer_outlined, size: 18.sp.clamp(16.0, 22.0)),
            ),
          ),
          Gap(8.w),
          CustomButton(
            text: 'post_prayer_custom_apply'.tr(),
            width: 82.w,
            height: 44.h,
            borderRadius: 12,
            fontSize: 12.5.sp.clamp(11.5, 15.0),
            onPressed: _applyTyped,
          ).buttonAnimation(),
        ],
      );

  Widget _stepperBar(BuildContext context, AppThemeColors appColors) => Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: appColors.cardBorder, width: 0.8),
        ),
        child: Row(
          children: [
            _stepBtn(context, Icons.remove_rounded, () => _select(widget.delayMinutes - 5), appColors),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _editingCustom = true),
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'post_prayer_custom_stepper'.tr(namedArgs: {'min': '${widget.delayMinutes}'}),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.sp.clamp(11.0, 14.5), fontWeight: FontWeight.w700, color: appColors.accentGold, fontFeatures: const [FontFeature.tabularFigures()]),
                        ),
                      ),
                      Gap(5.w),
                      Icon(Icons.edit_outlined, size: 13.sp.clamp(12.0, 16.0), color: appColors.textMuted),
                    ],
                  ),
                ),
              ),
            ),
            _stepBtn(context, Icons.add_rounded, () => _select(widget.delayMinutes + 5), appColors),
          ],
        ),
      );

  Widget _stepBtn(BuildContext context, IconData icon, VoidCallback onTap, AppThemeColors appColors) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(10.r), border: Border.all(color: appColors.cardBorder, width: 0.8)),
          child: Icon(icon, size: 18.sp.clamp(16.0, 22.0), color: appColors.accentGold),
        ),
      );
}
