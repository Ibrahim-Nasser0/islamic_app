import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/responsive/responsive.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/quran_bookmark.dart';
import '../../presentation/cubit/quran_state.dart';
import 'bookmark_card_item.dart';
import 'juz_card_item.dart';
import 'surah_card_item.dart';

typedef QuranOpenReaderCallback = void Function({
  required int surahNumber,
  int? ayahNumber,
});

/// Shared responsive grid for Surahs, Ajzaa, and Bookmarks parameterized by [columns].
class QuranCollectionGrid extends StatelessWidget {
  final QuranState state;
  final int columns;
  final QuranOpenReaderCallback onOpenReader;
  final ValueChanged<QuranBookmark> onConfirmRemoveBookmark;

  const QuranCollectionGrid({
    super.key,
    required this.state,
    required this.columns,
    required this.onOpenReader,
    required this.onConfirmRemoveBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    if (state.currentTab == QuranTab.surahs) {
      if (state.filteredSurahs.isEmpty) {
        return _emptyState('no_search_results'.tr(), appColors);
      }
      return ResponsiveCardGrid(
        columns: columns,
        children: state.filteredSurahs
            .map(
              (s) => SurahCardItem(
                surah: s,
                onTap: () => onOpenReader(surahNumber: s.number),
              ),
            )
            .toList(),
      );
    }

    if (state.currentTab == QuranTab.ajzaa) {
      return ResponsiveCardGrid(
        columns: columns,
        children: state.ajzaa
            .map(
              (j) => JuzCardItem(
                juz: j,
                onTap: () => onOpenReader(
                  surahNumber: j.startSurahNumber,
                  ayahNumber: j.startVerseNumber,
                ),
              ),
            )
            .toList(),
      );
    }

    if (state.bookmarks.isEmpty) {
      return _emptyState('no_bookmarks_yet'.tr(), appColors);
    }

    return ResponsiveCardGrid(
      columns: columns,
      children: state.bookmarks
          .map(
            (b) => BookmarkCardItem(
              bookmark: b,
              onTap: () => onOpenReader(
                surahNumber: b.surahNumber,
                ayahNumber: b.ayahNumber,
              ),
              onDelete: () => onConfirmRemoveBookmark(b),
            ),
          )
          .toList(),
    );
  }

  Widget _emptyState(String text, AppThemeColors appColors) => Padding(
        padding: EdgeInsets.symmetric(vertical: 30.h),
        child: Center(
          child: Text(text, style: TextStyle(color: appColors.textMuted)),
        ),
      );
}
