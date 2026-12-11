import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/widgets/custom_skeleton.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/azkar_state.dart';


import 'azkar_completion_banner.dart';
import 'azkar_progress_hud.dart';
import 'dhikr_interactive_card.dart';

/// Shared interactive Azkar scroll workspace reused in [AzkarCategoryScreen] and Desktop Master-Detail.
class AzkarCategoryScrollBody extends StatelessWidget {
  final double horizontalPadding;

  const AzkarCategoryScrollBody({
    super.key,
    this.horizontalPadding = 16,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarCubit, AzkarState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading ||
          prev.activeCategory != curr.activeCategory,
      builder: (context, state) {
        final category = state.activeCategory;
        if (state.isLoading || category == null) {
          return Padding(
            padding: EdgeInsets.all(horizontalPadding),
            child: Column(
              children: [
                CustomSkeleton(height: 80.h, borderRadius: 16.r),
                Gap(16.h),
                Expanded(
                  child: ListView.separated(
                    itemCount: 3,
                    separatorBuilder: (_, _) => Gap(12.h),
                    itemBuilder: (_, _) =>
                        CustomSkeleton(height: 130.h, borderRadius: 20.r),
                  ),
                ),
              ],
            ),
          );
        }

        final cubit = context.read<AzkarCubit>();
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8.h,
                horizontalPadding,
                16.h,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    AzkarProgressHud(
                      category: category,
                      onReset: cubit.resetActiveCategory,
                    ),
                    if (category.isAllCompleted) ...[
                      Gap(16.h),
                      const AzkarCompletionBanner(),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                36.h,
              ),
              sliver: SliverList.builder(
                itemCount: category.items.length,
                itemBuilder: (_, index) {
                  final item = category.items[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 14.h),
                    child: DhikrInteractiveCard(
                      item: item,
                      onTap: () => cubit.decrementDhikr(item.id),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
