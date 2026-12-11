import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';

/// Compact directional action tile used inside Mosque list cards.
class MosqueDirectionsButton extends StatelessWidget {
  final bool isNearest;
  final VoidCallback onTap;

  const MosqueDirectionsButton({
    super.key,
    required this.isNearest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Semantics(
      button: true,
      label: 'get_directions'.tr(),
      child: Tooltip(
        message: 'get_directions'.tr(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              AppHaptics.medium();
              onTap();
            },
            borderRadius: BorderRadius.circular(13.r.clamp(10.0, 16.0)),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13.r.clamp(10.0, 16.0)),
                gradient: isNearest
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          appColors.emeraldBevelTop,
                          appColors.emeraldBevelBottom,
                        ],
                      )
                    : null,
                color: isNearest
                    ? null
                    : theme.colorScheme.primary.withValues(alpha: 0.10),
                border: Border.all(
                  color: isNearest
                      ? appColors.accentGold.withValues(alpha: 0.5)
                      : theme.colorScheme.primary.withValues(alpha: 0.24),
                  width: 0.85,
                ),
              ),
              child: Icon(
                Icons.navigation_rounded,
                size: 20.sp.clamp(18.0, 23.0),
                color: isNearest
                    ? AppColors.accentLight
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
