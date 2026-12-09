import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:quran/quran.dart' as quran;

import '../../../../core/utils/haptics.dart';
import '../../domain/entities/quran_bookmark.dart';
import '../../domain/entities/surah_info.dart';
import '../../domain/repositories/quran_repository.dart';
import 'quran_state.dart';

/// Cubit managing Quran index navigation, search, bookmarks, and reader preferences.
class QuranCubit extends Cubit<QuranState> {
  final QuranRepository repository;

  QuranCubit({
    required this.repository,
    bool autoLoad = true,
  }) : super(const QuranState()) {
    if (autoLoad) {
      loadQuranData();
    }
  }

  Future<void> loadQuranData() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final surahs = repository.getSurahs();
      final ajzaa = repository.getAjzaa();
      final lastReadRes = await repository.getLastRead();
      final bookmarksRes = await repository.getBookmarks();
      final fontSizeRes = await repository.getFontSize();

      if (isClosed) return;

      String? errorKey;
      final lastRead = lastReadRes.fold(
        (f) {
          errorKey ??= 'quran_load_error';
          debugPrint('[QuranCubit] getLastRead failed: ${f.message}');
          return state.lastRead;
        },
        (v) => v,
      );
      final bookmarks = bookmarksRes.fold(
        (f) {
          errorKey ??= 'quran_load_error';
          debugPrint('[QuranCubit] getBookmarks failed: ${f.message}');
          return state.bookmarks;
        },
        (v) => v,
      );
      final fontSize = fontSizeRes.fold(
        (f) {
          debugPrint('[QuranCubit] getFontSize failed: ${f.message}');
          return state.fontSize;
        },
        (v) => v,
      );

      final filtered = _applyFilter(surahs, state.searchQuery);
      emit(
        state.copyWith(
          surahs: surahs,
          filteredSurahs: filtered,
          ajzaa: ajzaa,
          lastRead: lastRead,
          bookmarks: bookmarks,
          fontSize: fontSize,
          isLoading: false,
          errorMessage: errorKey,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('[QuranCubit] loadQuranData unexpected error: $e\n$stackTrace');
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: 'quran_load_error'));
      }
    }
  }

  void search(String query) {
    final filtered = _applyFilter(state.surahs, query);
    emit(state.copyWith(searchQuery: query, filteredSurahs: filtered));
  }

  static List<SurahInfo> _applyFilter(List<SurahInfo> items, String query) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) return items;
    return items.where((s) {
      final matchNum = s.number.toString() == cleanQuery;
      final matchAr = s.nameArabic.contains(cleanQuery);
      final matchEn = s.nameEnglish.toLowerCase().contains(cleanQuery);
      return matchNum || matchAr || matchEn;
    }).toList();
  }

  void setTab(QuranTab tab) {
    AppHaptics.selection();
    emit(state.copyWith(currentTab: tab));
  }

  Future<void> saveLastRead({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final bookmark = QuranBookmark(
      surahNumber: surahNumber,
      surahName: quran.getSurahNameArabic(surahNumber),
      ayahNumber: ayahNumber,
      timestamp: DateTime.now(),
    );
    final res = await repository.saveLastRead(bookmark);
    if (isClosed) return;
    res.fold(
      (f) => debugPrint('[QuranCubit] saveLastRead failed: ${f.message}'),
      (_) => emit(state.copyWith(lastRead: bookmark)),
    );
  }

  Future<void> toggleBookmark({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    AppHaptics.light();
    final bookmark = QuranBookmark(
      surahNumber: surahNumber,
      surahName: quran.getSurahNameArabic(surahNumber),
      ayahNumber: ayahNumber,
      timestamp: DateTime.now(),
    );
    final toggleRes = await repository.toggleBookmark(bookmark);
    if (isClosed) return;
    await toggleRes.fold(
      (f) async => debugPrint('[QuranCubit] toggleBookmark failed: ${f.message}'),
      (_) async {
        final listRes = await repository.getBookmarks();
        if (isClosed) return;
        listRes.fold(
          (f) => debugPrint('[QuranCubit] refresh bookmarks failed: ${f.message}'),
          (updated) => emit(state.copyWith(bookmarks: updated)),
        );
      },
    );
  }

  bool isBookmarked(int surahNumber, int ayahNumber) => state.bookmarks.any(
        (b) => b.surahNumber == surahNumber && b.ayahNumber == ayahNumber,
      );

  Future<void> setFontSize(double size) async {
    final clamped = size.clamp(16.0, 38.0);
    AppHaptics.selection();
    final res = await repository.saveFontSize(clamped);
    if (isClosed) return;
    res.fold(
      (f) => debugPrint('[QuranCubit] saveFontSize failed: ${f.message}'),
      (_) => emit(state.copyWith(fontSize: clamped)),
    );
  }

  void increaseFontSize() => setFontSize(state.fontSize + 2.0);
  void decreaseFontSize() => setFontSize(state.fontSize - 2.0);
}
