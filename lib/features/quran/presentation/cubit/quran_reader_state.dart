import 'package:equatable/equatable.dart';

import '../../domain/entities/quran_bookmark.dart';

/// Immutable presentation state for [QuranReaderScreen].
class QuranReaderState extends Equatable {
  final int currentSurahNumber;
  final bool isContinuousMode;
  final double fontSize;
  final List<QuranBookmark> bookmarks;
  final bool isLoading;

  const QuranReaderState({
    this.currentSurahNumber = 1,
    this.isContinuousMode = true,
    this.fontSize = 22.0,
    this.bookmarks = const [],
    this.isLoading = true,
  });

  bool isBookmarked(int surahNumber, int ayahNumber) => bookmarks.any(
        (b) => b.surahNumber == surahNumber && b.ayahNumber == ayahNumber,
      );

  QuranReaderState copyWith({
    int? currentSurahNumber,
    bool? isContinuousMode,
    double? fontSize,
    List<QuranBookmark>? bookmarks,
    bool? isLoading,
  }) {
    return QuranReaderState(
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      isContinuousMode: isContinuousMode ?? this.isContinuousMode,
      fontSize: fontSize ?? this.fontSize,
      bookmarks: bookmarks ?? this.bookmarks,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        currentSurahNumber,
        isContinuousMode,
        fontSize,
        bookmarks,
        isLoading,
      ];
}
