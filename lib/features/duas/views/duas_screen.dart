import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive_content_frame.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_segmented_control.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../domain/entities/dua_item.dart';
import '../presentation/cubit/duas_cubit.dart';
import '../presentation/cubit/duas_state.dart';
import 'widgets/dua_card.dart';

/// Full-screen offline library of authenticated Quranic, Prophetic, and daily Duas.
class DuasScreen extends StatelessWidget {
  final String? initialCategoryId;

  const DuasScreen({super.key, this.initialCategoryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DuasCubit>()..loadDuas(initialCategoryId: initialCategoryId),
      child: const _DuasView(),
    );
  }
}

class _DuasView extends StatefulWidget {
  const _DuasView();

  @override
  State<_DuasView> createState() => _DuasViewState();
}

class _DuasViewState extends State<_DuasView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'duas_library_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: BlocBuilder<DuasCubit, DuasState>(
        builder: (context, state) {
          final cubit = context.read<DuasCubit>();
          final filtered = state.filteredDuas;

          return ResponsiveContentFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Gap(12.h),
                CustomTextField(
                  controller: _searchCtrl,
                  hint: 'duas_search_hint'.tr(),
                  prefixIcon: Icon(Icons.search_rounded, color: appColors.textMuted),
                  suffixIcon: state.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.close_rounded, color: appColors.textMuted),
                          onPressed: () {
                            AppHaptics.light();
                            _searchCtrl.clear();
                            cubit.updateSearchQuery('');
                          },
                        ),
                  onChanged: cubit.updateSearchQuery,
                ),
                Gap(12.h),
                CustomSegmentedControl(
                  options: [
                    'duas_tab_all'.tr(namedArgs: {'count': '${state.allDuas.length}'}),
                    'duas_tab_favorites'.tr(namedArgs: {'count': '${state.favoriteIds.length}'}),
                  ],
                  selectedIndex: state.selectedTab,
                  onValueChanged: cubit.setTab,
                ),
                Gap(10.h),
                SizedBox(
                  height: 36.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DuaCategoryType.values.length,
                    separatorBuilder: (_, _) => Gap(8.w),
                    itemBuilder: (context, idx) {
                      final cat = DuaCategoryType.values[idx];
                      final isSelected = state.selectedCategoryId == cat.id;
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
                Gap(12.h),
                Expanded(
                  child: state.isLoading
                      ? ListView.separated(
                          itemCount: 4,
                          separatorBuilder: (_, _) => Gap(12.h),
                          itemBuilder: (_, _) => const CustomSkeleton(height: 150),
                        )
                      : filtered.isEmpty
                          ? _DuasEmptyState(isFavTab: state.selectedTab == 1)
                          : ListView.separated(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.only(bottom: 24.h),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => Gap(12.h),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                return DuaCard(
                                  item: item,
                                  isFavorite: state.favoriteIds.contains(item.id),
                                  remainingCount: state.remainingFor(item),
                                  onToggleFavorite: () => cubit.toggleFavorite(item.id),
                                  onTapCounter: () => cubit.tapCounter(item),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DuasEmptyState extends StatelessWidget {
  final bool isFavTab;

  const _DuasEmptyState({required this.isFavTab});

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
              isFavTab ? Icons.favorite_border_rounded : Icons.search_off_rounded,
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
