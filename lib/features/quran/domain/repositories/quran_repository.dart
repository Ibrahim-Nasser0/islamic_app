import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/juz_info.dart';
import '../../domain/entities/quran_bookmark.dart';
import '../../domain/entities/surah_info.dart';

/// Repository contract for Quran catalog metadata, bookmarks, reading state, and preferences.
abstract class QuranRepository {
  List<SurahInfo> getSurahs();
  List<JuzInfo> getAjzaa();
  Future<Either<Failure, QuranBookmark?>> getLastRead();
  Future<Either<Failure, void>> saveLastRead(QuranBookmark bookmark);
  Future<Either<Failure, List<QuranBookmark>>> getBookmarks();
  Future<Either<Failure, void>> toggleBookmark(QuranBookmark bookmark);
  Future<Either<Failure, double>> getFontSize();
  Future<Either<Failure, void>> saveFontSize(double size);
}
