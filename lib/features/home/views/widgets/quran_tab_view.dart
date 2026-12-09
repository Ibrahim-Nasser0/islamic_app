import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive_card_grid.dart';
import '../../../../core/responsive/responsive_content_frame.dart';
import '../../../../core/responsive/window_size_class.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/dialogs.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/custom_segmented_control.dart';
import '../../../quran/domain/entities/quran_bookmark.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/presentation/cubit/quran_state.dart';
import '../../../quran/views/widgets/bookmark_card_item.dart';
import '../../../quran/views/widgets/juz_card_item.dart';
import '../../../quran/views/widgets/quran_last_read_card.dart';
import '../../../quran/views/widgets/quran_search_field.dart';
import '../../../quran/views/widgets/surah_card_item.dart';

/// Tab 1: Holy Quran Overview with full Surahs, Juz index, and safe bookmark deletion.
class QuranTabView extends StatelessWidget {
  const QuranTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QuranCubit>(),
      child: const _QuranTabContent(),
    );
  }
}

class _QuranTabContent extends StatelessWidget {
  const _QuranTabContent();

  void _openReader(
    BuildContext context, {
    required int surahNumber,
    int? ayahNumber,
  }) {
    Navigator.pushNamed(
      context,
      Routes.quranReader,
      arguments: {
        'surahNumber': surahNumber,
        'initialAyah': ayahNumber ?? 1,
      },
    ).then((_) {
      if (context.mounted) {
        context.read<QuranCubit>().loadQuranData();
      }
    });
  }

  Future<void> _confirmRemoveBookmark(
    BuildContext context,
    QuranBookmark bookmark,
  ) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'delete_bookmark_title'.tr(),
      message: 'delete_bookmark_msg'.tr(
        namedArgs: {'surah': bookmark.surahName, 'ayah': '${bookmark.ayahNumber}'},
      ),
      confirmText: 'delete',
      cancelText: 'cancel',
      icon: Icons.delete_outline_rounded,
      iconColor: Theme.of(context).colorScheme.error,
      confirmButtonColor: const Color(0xFFEF4444),
    );
    if (confirmed == true && context.mounted) {
      await context.read<QuranCubit>().toggleBookmark(
            surahNumber: bookmark.surahNumber,
            ayahNumber: bookmark.ayahNumber,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final bottomPad = context.bottomNavClearance();
    final cubit = context.read<QuranCubit>();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 14.h, bottom: bottomPad),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocSelector<QuranCubit, QuranState, QuranBookmark?>(
              selector: (s) => s.lastRead,
              builder: (context, lastRead) => QuranLastReadCard(
                lastRead: lastRead,
                onResume: () => _openReader(
                  context,
                  surahNumber: lastRead?.surahNumber ?? 18,
                  ayahNumber: lastRead?.ayahNumber ?? 1,
                ),
              ),
            ),
            Gap(14.h),
            QuranSearchField(onChanged: cubit.search),
            Gap(12.h),
            BlocBuilder<QuranCubit, QuranState>(
              buildWhen: (prev, curr) =>
                  prev.currentTab != curr.currentTab ||
                  prev.bookmarks.length != curr.bookmarks.length,
              builder: (context, state) => CustomSegmentedControl(
                options: [
                  '${"surahs".tr()} (114)',
                  '${"ajzaa".tr()} (30)',
                  '${"bookmarks".tr()} (${state.bookmarks.length})',
                ],
                selectedIndex: state.currentTab.index,
                onValueChanged: (i) => cubit.setTab(QuranTab.values[i]),
              ),
            ),
            Gap(12.h),
            BlocBuilder<QuranCubit, QuranState>(
              buildWhen: (prev, curr) =>
                  prev.currentTab != curr.currentTab ||
                  prev.filteredSurahs != curr.filteredSurahs ||
                  prev.ajzaa != curr.ajzaa ||
                  prev.bookmarks != curr.bookmarks,
              builder: (context, state) =>
                  _buildTabContent(context, state, appColors),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(
    BuildContext context,
    QuranState state,
    AppThemeColors appColors,
  ) {
    if (state.currentTab == QuranTab.surahs) {
      if (state.filteredSurahs.isEmpty) {
        return _emptyState('no_search_results'.tr(), appColors);
      }
      return ResponsiveCardGrid(
        children: state.filteredSurahs
            .map((s) => SurahCardItem(
                surah: s, onTap: () => _openReader(context, surahNumber: s.number)))
            .toList(),
      );
    }
    if (state.currentTab == QuranTab.ajzaa) {
      return ResponsiveCardGrid(
        children: state.ajzaa
            .map((j) => JuzCardItem(
                juz: j,
                onTap: () => _openReader(context,
                    surahNumber: j.startSurahNumber, ayahNumber: j.startVerseNumber)))
            .toList(),
      );
    }
    if (state.bookmarks.isEmpty) {
      return _emptyState('no_bookmarks_yet'.tr(), appColors);
    }
    return ResponsiveCardGrid(
      children: state.bookmarks
          .map((b) => BookmarkCardItem(
              bookmark: b,
              onTap: () => _openReader(context,
                  surahNumber: b.surahNumber, ayahNumber: b.ayahNumber),
              onDelete: () => _confirmRemoveBookmark(context, b)))
          .toList(),
    );
  }

  Widget _emptyState(String text, AppThemeColors appColors) => Padding(
        padding: EdgeInsets.symmetric(vertical: 30.h),
        child: Center(child: Text(text, style: TextStyle(color: appColors.textMuted))),
      );
}
