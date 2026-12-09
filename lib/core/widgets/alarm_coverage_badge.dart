import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../services/native/permission_readiness_state.dart';
import '../utils/extensions.dart';

/// Displays native self-renewing alarm coverage status inside the readiness sheet.
class AlarmCoverageBadge extends StatelessWidget {
  final PermissionReadinessState state;

  const AlarmCoverageBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final hasWindow =
        state.infiniteCalculation || state.cachedDaysRemaining > 0;
    final active = state.autoRenewActive && hasWindow;
    final tint = active ? appColors.statusSuccess : appColors.accentGold;
    final String label;
    if (!active) {
      label = 'perm_coverage_pending'.tr();
    } else if (state.infiniteCalculation) {
      label = 'perm_coverage_infinite'.tr(namedArgs: {
        'scheduled': '${state.scheduledDaysAhead}',
      });
    } else {
      label = 'perm_coverage_active'.tr(namedArgs: {
        'scheduled': '${state.scheduledDaysAhead}',
        'cached': '${state.cachedDaysRemaining}',
      });
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tint.withValues(alpha: 0.28), width: 0.8),
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.autorenew_rounded : Icons.schedule_rounded,
            size: 16.sp,
            color: tint,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: appColors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
