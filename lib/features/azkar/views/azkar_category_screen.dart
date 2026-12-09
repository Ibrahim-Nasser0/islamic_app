import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/azkar_cubit.dart';
import '../presentation/cubit/azkar_state.dart';
import 'widgets/azkar_completion_banner.dart';
import 'widgets/azkar_progress_hud.dart';
import 'widgets/dhikr_interactive_card.dart';

/// Category Azkar screen with lazy [SliverList.builder] and scoped rebuilds.
class AzkarCategoryScreen extends StatelessWidget {
  final String categoryId;

  const AzkarCategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AzkarCubit>()..selectCategory(categoryId),
      child: const _AzkarCategoryView(),
    );
  }
}

class _AzkarCategoryView extends StatelessWidget {
  const _AzkarCategoryView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarCubit, AzkarState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading ||
          prev.activeCategory != curr.activeCategory ||
          prev.errorMessage != curr.errorMessage,
      builder: (context, state) {
        final category = state.activeCategory;
        final title = category != null ? category.titleKey.tr() : 'azkar'.tr();

        return Scaffold(
          appBar: CustomAppBar(
            title: title,
            showBackButton: true,
            showSettingsButton: false,
          ),
          body: state.isLoading || category == null
              ? _buildLoadingSkeleton()
              : _buildContent(context, state),
        );
      },
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          CustomSkeleton(height: 80.h, borderRadius: 16.r),
          Gap(16.h),
          Expanded(
            child: ListView.separated(
              itemCount: 3,
              separatorBuilder: (_, _) => Gap(12.h),
              itemBuilder: (_, _) =>
                  CustomSkeleton(height: 140.h, borderRadius: 20.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, AzkarState state) {
    final category = state.activeCategory!;
    final cubit = context.read<AzkarCubit>();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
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
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 40.h),
          sliver: SliverList.builder(
            itemCount: category.items.length,
            itemBuilder: (context, index) {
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
  }
}
