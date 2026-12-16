import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/seasonal_entities.dart';

/// Shared interactive Eid Sunnah checklist card list.
class EidSunnahChecklist extends StatelessWidget {
  final List<SeasonalChecklistItem> sunnahs;
  final Set<String> checkedIds;
  final ValueChanged<String> onToggle;

  const EidSunnahChecklist({
    super.key,
    required this.sunnahs,
    required this.checkedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'eid_sunnahs_title'.tr(),
          style: TextStyle(
            fontSize: 14.5.sp.clamp(13.5, 18.0),
            fontWeight: FontWeight.bold,
            color: appColors.textPrimary,
          ),
        ),
        Gap(10.h.clamp(8.0, 14.0)),
        ...sunnahs.map((item) {
          final checked = checkedIds.contains(item.id);
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h.clamp(8.0, 12.0)),
            child: Material(
              color: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r.clamp(12.0, 16.0)),
                side: BorderSide(
                  color: checked
                      ? theme.colorScheme.primary.withValues(alpha: 0.45)
                      : appColors.cardBorder,
                  width: 0.85,
                ),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r.clamp(12.0, 16.0)),
                ),
                onTap: () {
                  AppHaptics.selection();
                  onToggle(item.id);
                },
                leading: Icon(
                  checked ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: checked ? theme.colorScheme.primary : appColors.textMuted,
                ),
                title: Text(
                  item.titleFor(lang),
                  style: TextStyle(
                    fontSize: 13.sp.clamp(12.0, 15.5),
                    fontWeight: FontWeight.w600,
                    color: appColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
