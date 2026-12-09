import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/routes/routes.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/hadith_cubit.dart';
import '../presentation/cubit/hadith_state.dart';
import 'widgets/hadith_card_item.dart';
import 'widgets/hadith_filter_bar.dart';

/// Paginated Hadith catalog screen with isolated search/filter header and localized defaults.
class HadithListScreen extends StatelessWidget {
  final String bookId;
  final String bookTitle;

  const HadithListScreen({
    super.key,
    this.bookId = 'nawawi',
    this.bookTitle = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HadithCubit>()..loadHadiths(bookId),
      child: _HadithListView(bookId: bookId, bookTitle: bookTitle),
    );
  }
}

class _HadithListView extends StatefulWidget {
  final String bookId;
  final String bookTitle;

  const _HadithListView({required this.bookId, required this.bookTitle});

  @override
  State<_HadithListView> createState() => _HadithListViewState();
}

class _HadithListViewState extends State<_HadithListView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      context.read<HadithCubit>().loadMoreHadiths();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final cubit = context.read<HadithCubit>();
    final showGradeFilter = widget.bookId == 'riyad' ||
        widget.bookId == 'riyad_assalihin' ||
        widget.bookId == 'nawawi' ||
        widget.bookId == 'nawawi_forty';
    final resolvedTitle = widget.bookTitle.trim().isNotEmpty
        ? widget.bookTitle
        : 'nawawi_forty'.tr();

    return Scaffold(
      appBar: CustomAppBar(
        title: resolvedTitle,
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: Column(
        children: [
          BlocBuilder<HadithCubit, HadithState>(
            buildWhen: (p, c) =>
                p.gradeFilter != c.gradeFilter || p.totalCount != c.totalCount,
            builder: (_, state) => HadithFilterBar(
              controller: _searchController,
              selectedGrade: state.gradeFilter,
              totalCount: state.totalCount,
              showGradeFilter: showGradeFilter,
              onSearchChanged: cubit.searchHadiths,
              onGradeSelected: cubit.setGradeFilter,
            ),
          ),
          Expanded(
            child: BlocBuilder<HadithCubit, HadithState>(
              buildWhen: (p, c) =>
                  p.isLoading != c.isLoading ||
                  p.hadiths != c.hadiths ||
                  p.isLoadingMore != c.isLoadingMore ||
                  p.errorMessage != c.errorMessage,
              builder: (_, state) => _buildListBody(state, appColors),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(HadithState state, AppThemeColors appColors) {
    if (state.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.r),
        child: ListView.separated(
          itemCount: 5,
          separatorBuilder: (_, _) => Gap(12.h),
          itemBuilder: (_, _) => CustomSkeleton(height: 110.h, borderRadius: 16.r),
        ),
      );
    }
    if (state.hadiths.isEmpty) {
      return Center(
        child: Text(
          'no_search_results'.tr(),
          style: TextStyle(fontSize: 14.sp, color: appColors.textMuted),
        ),
      );
    }
    return ListView.separated(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      itemCount: state.hadiths.length + (state.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, _) => Gap(12.h),
      itemBuilder: (context, index) {
        if (index >= state.hadiths.length) {
          return CustomSkeleton(height: 84.h, borderRadius: 16.r);
        }
        final hadith = state.hadiths[index];
        return HadithCardItem(
          hadith: hadith,
          onTap: () => AppRouter.navigateTo(
            context,
            Routes.hadithDetail,
            arguments: {'hadith': hadith},
          ),
        );
      },
    );
  }
}
