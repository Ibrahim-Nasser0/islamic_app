import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/responsive/responsive.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/custom_segmented_control.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../presentation/cubit/duas_cubit.dart';
import '../../presentation/cubit/duas_state.dart';
import 'dua_card.dart';
import 'duas_category_strip.dart';

/// Shared search field & All/Favorites toggle bound to [DuasCubit].
class DuasSearchAndTabs extends StatelessWidget {
  final TextEditingController searchController;
  final bool verticalGapLarge;

  const DuasSearchAndTabs({
    super.key,
    required this.searchController,
    this.verticalGapLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final cubit = context.read<DuasCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocSelector<DuasCubit, DuasState, bool>(
          selector: (s) => s.searchQuery.isNotEmpty,
          builder: (_, hasQuery) => CustomTextField(
            controller: searchController,
            hint: 'duas_search_hint'.tr(),
            prefixIcon: Icon(Icons.search_rounded, color: appColors.textMuted),
            suffixIcon: !hasQuery
                ? null
                : IconButton(
                    icon: Icon(Icons.close_rounded, color: appColors.textMuted),
                    onPressed: () {
                      AppHaptics.light();
                      searchController.clear();
                      cubit.updateSearchQuery('');
                    },
                  ),
            onChanged: cubit.updateSearchQuery,
          ),
        ),
        Gap(verticalGapLarge ? 14 : 12.h),
        BlocBuilder<DuasCubit, DuasState>(
          buildWhen: (p, c) =>
              p.selectedTab != c.selectedTab ||
              p.allDuas.length != c.allDuas.length ||
              p.favoriteIds.length != c.favoriteIds.length,
          builder: (_, state) => CustomSegmentedControl(
            options: [
              'duas_tab_all'.tr(namedArgs: {'count': '${state.allDuas.length}'}),
              'duas_tab_favorites'.tr(namedArgs: {'count': '${state.favoriteIds.length}'}),
            ],
            selectedIndex: state.selectedTab,
            onValueChanged: cubit.setTab,
          ),
        ),
      ],
    );
  }
}

/// Shared filtered Duas feed rendering 1 column on mobile or multi-column grid on wide views.
class DuasCardsFeed extends StatelessWidget {
  final int columns;
  final double horizontalPadding;

  const DuasCardsFeed({
    super.key,
    this.columns = 1,
    this.horizontalPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DuasCubit>();

    return BlocBuilder<DuasCubit, DuasState>(
      buildWhen: (p, c) =>
          p.isLoading != c.isLoading ||
          p.selectedTab != c.selectedTab ||
          p.selectedCategoryId != c.selectedCategoryId ||
          p.searchQuery != c.searchQuery ||
          p.favoriteIds != c.favoriteIds ||
          p.sessionRemainingCounts != c.sessionRemainingCounts ||
          p.allDuas != c.allDuas,
      builder: (_, state) {
        if (state.isLoading) {
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            itemCount: 4,
            separatorBuilder: (_, _) => Gap(12.h),
            itemBuilder: (_, _) => const CustomSkeleton(height: 150),
          );
        }
        final filtered = state.filteredDuas;
        if (filtered.isEmpty) {
          return DuasEmptyState(isFavTab: state.selectedTab == 1);
        }
        final cards = filtered
            .map(
              (item) => DuaCard(
                item: item,
                isFavorite: state.favoriteIds.contains(item.id),
                remainingCount: state.remainingFor(item),
                onToggleFavorite: () => cubit.toggleFavorite(item.id),
                onTapCounter: () => cubit.tapCounter(item),
              ),
            )
            .toList();

        if (columns <= 1) {
          return ListView.separated(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              0,
              horizontalPadding,
              24.h,
            ),
            itemCount: cards.length,
            separatorBuilder: (_, _) => Gap(12.h),
            itemBuilder: (_, i) => cards[i],
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            4,
            horizontalPadding,
            28,
          ),
          child: ResponsiveCardGrid(
            columns: columns,
            horizontalSpacing: 14,
            verticalSpacing: 12,
            children: cards,
          ),
        );
      },
    );
  }
}
