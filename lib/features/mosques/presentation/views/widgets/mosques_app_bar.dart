import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/widgets.dart';

/// Celestial Sanctuary AppBar with live count badge, refresh action, & optional Map/List segmented toggle.
class MosquesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int mosquesCount;
  final bool isMapView;
  final bool showViewToggle;
  final ValueChanged<bool> onSelectMapView;
  final VoidCallback onRefresh;

  const MosquesAppBar({
    super.key,
    required this.mosquesCount,
    required this.isMapView,
    this.showViewToggle = true,
    required this.onSelectMapView,
    required this.onRefresh,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        showViewToggle ? 118.h.clamp(114.0, 164.0) : 76.h.clamp(70.0, 92.0),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(4.w, 4.h, 10.w, 2.h),
              child: Row(
                children: [
                  const BackButton(),
                  RubElHizbMark(size: 13.w.clamp(12.0, 16.0), color: appColors.accentGold),
                  Gap(8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'nearby_mosques'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 15.5.sp.clamp(14.0, 18.5),
                          ),
                        ),
                        Text(
                          mosquesCount > 0
                              ? 'mosques_count_found'.tr(namedArgs: {'count': '$mosquesCount'})
                              : 'nearby_mosques_subtitle'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: appColors.textMuted,
                            fontSize: 11.sp.clamp(10.0, 13.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap(6.w),
                  Semantics(
                    button: true,
                    label: 'retry'.tr(),
                    child: Tooltip(
                      message: 'retry'.tr(),
                      child: InkWell(
                        onTap: () {
                          AppHaptics.light();
                          onRefresh();
                        },
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40.r.clamp(38.0, 46.0),
                          height: 40.r.clamp(38.0, 46.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: appColors.surfaceSubtle,
                            border: Border.all(color: appColors.cardBorder, width: 0.8),
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            size: 20.sp.clamp(18.0, 23.0),
                            color: appColors.accentGold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showViewToggle)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16.w.clamp(12.0, 20.0),
                  2.h.clamp(2.0, 4.0),
                  16.w.clamp(12.0, 20.0),
                  8.h.clamp(6.0, 10.0),
                ),
                child: CustomSegmentedControl(
                  height: 38.h.clamp(36.0, 44.0),
                  options: ['view_map'.tr(), 'view_list'.tr()],
                  selectedIndex: isMapView ? 0 : 1,
                  onValueChanged: (idx) => onSelectMapView(idx == 0),
                ),
              ),
            const GoldHairlineDivider(),
          ],
        ),
      ),
    );
  }
}
