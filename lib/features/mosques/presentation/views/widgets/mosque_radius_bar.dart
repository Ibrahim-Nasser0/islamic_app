import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';

/// Sanctuary search radius selector supporting floating frosted Map mode & pinned List mode.
class MosqueRadiusBar extends StatelessWidget {
  final double selectedRadius;
  final ValueChanged<double> onRadiusChanged;
  final bool floating;

  const MosqueRadiusBar({
    super.key,
    required this.selectedRadius,
    required this.onRadiusChanged,
    this.floating = false,
  });

  static const List<({String labelKey, double meters})> _radiusOptions = [
    (labelKey: 'radius_500m', meters: 500.0),
    (labelKey: 'radius_1km', meters: 1000.0),
    (labelKey: 'radius_3km', meters: 3000.0),
    (labelKey: 'radius_5km', meters: 5000.0),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final pillsRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _radiusOptions.map((opt) {
        final isSelected = (selectedRadius - opt.meters).abs() < 1.0;
        final label = opt.labelKey.tr();
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.5.w),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: label,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (!isSelected) {
                      AppHaptics.selection();
                      onRadiusChanged(opt.meters);
                    }
                  },
                  borderRadius: BorderRadius.circular(11.r),
                  child: AnimatedContainer(
                    duration: disableAnim ? Duration.zero : const Duration(milliseconds: 200),
                    constraints: const BoxConstraints(minHeight: 36),
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11.r),
                      gradient: isSelected
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [appColors.emeraldBevelTop, appColors.emeraldBevelBottom],
                            )
                          : null,
                      color: isSelected ? null : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? appColors.accentGold.withValues(alpha: 0.55)
                            : Colors.transparent,
                        width: 0.85,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.5.sp.clamp(10.5, 14.0),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? AppColors.quranPage : theme.colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );

    return Container(
      margin: floating
          ? EdgeInsets.symmetric(
              horizontal: 14.w.clamp(10.0, 20.0),
              vertical: 10.h.clamp(8.0, 14.0),
            )
          : EdgeInsets.fromLTRB(
              16.w.clamp(12.0, 20.0),
              10.h.clamp(8.0, 12.0),
              16.w.clamp(12.0, 20.0),
              6.h.clamp(4.0, 8.0),
            ),
      padding: EdgeInsets.all(4.r.clamp(3.0, 6.0)),
      decoration: BoxDecoration(
        color: floating
            ? theme.colorScheme.surface.withValues(alpha: 0.94)
            : appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(15.r.clamp(12.0, 18.0)),
        border: Border.all(
          color: floating
              ? appColors.accentGold.withValues(alpha: 0.36)
              : appColors.cardBorder,
          width: 0.9,
        ),
        boxShadow: floating ? appColors.cardShadow : null,
      ),
      child: pillsRow,
    );
  }
}
