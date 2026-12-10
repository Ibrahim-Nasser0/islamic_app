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

  const PostPrayerDelayPicker({
    super.key,
    required this.delayMinutes,
    required this.onDelayChanged,
  });

  @override
  State<PostPrayerDelayPicker> createState() => _PostPrayerDelayPickerState();
}

class _PostPrayerDelayPickerState extends State<PostPrayerDelayPicker> {
  static const List<int> _presets = [15, 20, 30, 45, 60];
  late final TextEditingController _controller;
  bool _editingCustom = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.delayMinutes}');
  }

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

  void _step(int delta) {
    final next = (widget.delayMinutes + delta).clamp(5, 120);
    if (next == widget.delayMinutes) return;
    AppHaptics.selection();
    _controller.text = '$next';
    widget.onDelayChanged(next);
  }

  void _applyTyped() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed != null) {
      final clamped = parsed.clamp(5, 120);
      _controller.text = '$clamped';
      AppHaptics.selection();
      widget.onDelayChanged(clamped);
    }
    setState(() => _editingCustom = false);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'post_prayer_delay_label'.tr(),
          style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
        ),
        Gap(8.h),
        Row(
          children: List.generate(_presets.length, (i) {
            final min = _presets[i];
            final selected = widget.delayMinutes == min;
            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: i < _presets.length - 1 ? 6.w : 0),
                child: InkWell(
                  onTap: () {
                    AppHaptics.selection();
                    _controller.text = '$min';
                    setState(() => _editingCustom = false);
                    widget.onDelayChanged(min);
                  },
                  borderRadius: BorderRadius.circular(11.r),
                  child: AnimatedContainer(
                    duration: disableAnim ? Duration.zero : const Duration(milliseconds: 180),
                    height: 40.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11.r),
                      gradient: selected ? LinearGradient(colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom]) : null,
                      color: selected ? null : appColors.surfaceSubtle,
                      border: Border.all(
                        color: selected ? appColors.accentGold.withValues(alpha: 0.6) : appColors.cardBorder,
                        width: 0.9,
                      ),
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
          }),
        ),
        Gap(8.h),
        if (_editingCustom)
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _controller,
                  hint: 'post_prayer_custom_hint'.tr(),
                  keyboardType: TextInputType.number,
                  prefixIcon: Icon(Icons.timer_outlined, size: 18.sp),
                ),
              ),
              Gap(8.w),
              CustomButton(
                text: 'post_prayer_custom_apply'.tr(),
                width: 82.w,
                height: 44.h,
                borderRadius: 12,
                fontSize: 12.5.sp,
                onPressed: _applyTyped,
              ).buttonAnimation(),
            ],
          )
        else
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: appColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: appColors.cardBorder, width: 0.8),
            ),
            child: Row(
              children: [
                _stepBtn(context, Icons.remove_rounded, () => _step(-5), appColors),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _editingCustom = true),
                    borderRadius: BorderRadius.circular(8.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'post_prayer_custom_stepper'.tr(namedArgs: {'min': '${widget.delayMinutes}'}),
                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700, color: appColors.accentGold, fontFeatures: const [FontFeature.tabularFigures()]),
                          ),
                          Gap(5.w),
                          Icon(Icons.edit_outlined, size: 13.sp, color: appColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                ),
                _stepBtn(context, Icons.add_rounded, () => _step(5), appColors),
              ],
            ),
          ),
      ],
    );
  }

  Widget _stepBtn(BuildContext context, IconData icon, VoidCallback onTap, AppThemeColors appColors) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(10.r), border: Border.all(color: appColors.cardBorder, width: 0.8)),
          child: Icon(icon, size: 18.sp, color: appColors.accentGold),
        ),
      );
}
