import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:quran/quran.dart' as quran;

import '../../../../core/utils/haptics.dart';
import '../../domain/entities/quran_bookmark.dart';
import '../../domain/repositories/quran_repository.dart';
import 'quran_reader_state.dart';

/// Lightweight Cubit scoped to [QuranReaderScreen] avoiding redundant index reloads.
class QuranReaderCubit extends Cubit<QuranReaderState> {
  final QuranRepository _repository;

  QuranReaderCubit({required QuranRepository repository})
      : _repository = repository,
        super(const QuranReaderState());

  Future<void> initialize({required int initialSurahNumber}) async {
    final safeSurah = initialSurahNumber.clamp(1, 114);
    emit(state.copyWith(currentSurahNumber: safeSurah, isLoading: true));

    final fontSizeRes = await _repository.getFontSize();
    final bookmarksRes = await _repository.getBookmarks();
    if (isClosed) return;

    final fontSize = fontSizeRes.fold(
      (f) {
        debugPrint('[QuranReaderCubit] getFontSize failed: ${f.message}');
        return state.fontSize;
      },
      (v) => v,
    );
    final bookmarks = bookmarksRes.fold(
      (f) {
        debugPrint('[QuranReaderCubit] getBookmarks failed: ${f.message}');
        return state.bookmarks;
      },
      (v) => v,
    );

    emit(
      state.copyWith(
        fontSize: fontSize,
        bookmarks: bookmarks,
        isLoading: false,
      ),
    );
  }

  void changeSurah(int newSurah) {
    if (newSurah < 1 || newSurah > 114 || newSurah == state.currentSurahNumber) {
      return;
    }
    AppHaptics.selection();
    emit(state.copyWith(currentSurahNumber: newSurah));
  }

  void toggleReadingMode() {
    AppHaptics.light();
    emit(state.copyWith(isContinuousMode: !state.isContinuousMode));
  }

  Future<void> setFontSize(double size) async {
    final clamped = size.clamp(16.0, 38.0);
    if (clamped == state.fontSize) return;
    AppHaptics.selection();
    final res = await _repository.saveFontSize(clamped);
    if (isClosed) return;
    res.fold(
      (f) => debugPrint('[QuranReaderCubit] saveFontSize failed: ${f.message}'),
      (_) => emit(state.copyWith(fontSize: clamped)),
    );
  }

  void increaseFontSize() => setFontSize(state.fontSize + 2.0);
  void decreaseFontSize() => setFontSize(state.fontSize - 2.0);

  Future<bool> saveLastRead(int ayahNumber) async {
    final bookmark = QuranBookmark(
      surahNumber: state.currentSurahNumber,
      surahName: quran.getSurahNameArabic(state.currentSurahNumber),
      ayahNumber: ayahNumber,
      timestamp: DateTime.now(),
    );
    final res = await _repository.saveLastRead(bookmark);
    return res.fold(
      (f) {
        debugPrint('[QuranReaderCubit] saveLastRead failed: ${f.message}');
        return false;
      },
      (_) => true,
    );
  }

  Future<void> toggleBookmark(int ayahNumber) async {
    AppHaptics.light();
    final bookmark = QuranBookmark(
      surahNumber: state.currentSurahNumber,
      surahName: quran.getSurahNameArabic(state.currentSurahNumber),
      ayahNumber: ayahNumber,
      timestamp: DateTime.now(),
    );
    final res = await _repository.toggleBookmark(bookmark);
    if (isClosed) return;
    await res.fold(
      (f) async =>
          debugPrint('[QuranReaderCubit] toggleBookmark failed: ${f.message}'),
      (_) async {
        final refreshed = await _repository.getBookmarks();
        if (isClosed) return;
        refreshed.fold(
          (f) => debugPrint('[QuranReaderCubit] reload bookmarks failed: ${f.message}'),
          (list) => emit(state.copyWith(bookmarks: list)),
        );
      },
    );
  }
}
