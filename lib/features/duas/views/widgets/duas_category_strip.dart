import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/dua_item.dart';
import '../../presentation/cubit/duas_cubit.dart';
import '../../presentation/cubit/duas_state.dart';

/// Horizontal scrollable category filter chips for the Duas library.
class DuasCategoryStrip extends StatelessWidget {
  const DuasCategoryStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final cubit = context.read<DuasCubit>();

    return BlocSelector<DuasCubit, DuasState, String>(
      selector: (s) => s.selectedCategoryId,
      builder: (_, selectedCategoryId) => SizedBox(
        height: 36.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: DuaCategoryType.values.length,
          separatorBuilder: (_, _) => Gap(8.w),
          itemBuilder: (_, idx) {
            final cat = DuaCategoryType.values[idx];
            final isSelected = selectedCategoryId == cat.id;
            return ChoiceChip(
              label: Text(cat.labelKey.tr()),
              selected: isSelected,
              onSelected: (_) {
                AppHaptics.selection();
                cubit.selectCategory(cat.id);
              },
              selectedColor: theme.colorScheme.primary.withValues(alpha: 0.14),
              backgroundColor: appColors.surfaceSubtle,
              side: BorderSide(
                color: isSelected
                    ? theme.colorScheme.primary
                    : appColors.cardBorder,
                width: 0.85,
              ),
              labelStyle: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected
                    ? theme.colorScheme.primary
                    : appColors.textSecondary,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Empty search or favorites placeholder for [DuasScreen].
class DuasEmptyState extends StatelessWidget {
  final bool isFavTab;
  const DuasEmptyState({super.key, required this.isFavTab});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFavTab
                  ? Icons.favorite_border_rounded
                  : Icons.search_off_rounded,
              size: 42.sp,
              color: appColors.accentGold,
            ),
            Gap(10.h),
            Text(
              isFavTab ? 'duas_empty_favs'.tr() : 'duas_empty_search'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: appColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
