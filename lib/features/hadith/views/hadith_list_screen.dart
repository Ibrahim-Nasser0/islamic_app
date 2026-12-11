import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/routes/routes.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/hadith_cubit.dart';
import '../presentation/cubit/hadith_state.dart';
import 'widgets/desktop/hadith_list_desktop_layout.dart';
import 'widgets/hadith_card_item.dart';
import 'widgets/hadith_filter_bar.dart';

/// Paginated Hadith catalog supporting Mobile/Tablet list and Desktop Master-Detail view.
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
              builder: (_, state) => _buildBody(state, appColors),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(HadithState state, AppThemeColors appColors) {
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

    return AdaptiveLayoutBuilder.tiered(
      mobile: AdaptiveTierSlot.all((_, _, spec) => _buildSingleList(state, spec)),
      tablet: AdaptiveTierSlot.all(
        (_, _, spec) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: spec.contentMaxWidth),
            child: _buildSingleList(state, spec),
          ),
        ),
      ),
      desktop: AdaptiveTierSlot.all(
        (_, _, spec) => HadithListDesktopLayout(
          state: state,
          scrollController: _scrollController,
          spec: spec,
        ),
      ),
    );
  }

  Widget _buildSingleList(HadithState state, ResponsiveSpec spec) {
    return ListView.separated(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(spec.horizontalGutter, 0, spec.horizontalGutter, 32.h),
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
