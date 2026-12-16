import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran;

import '../../presentation/cubit/quran_reader_cubit.dart';
import '../../presentation/cubit/quran_reader_state.dart';
import 'quran_ayah_tile.dart';
import 'quran_continuous_view.dart';
import 'surah_header_banner.dart';
import 'surah_navigation_row.dart';

/// Shared Mushaf scroll body reused across Mobile, Tablet, and Desktop reader layouts.
class QuranReaderScrollView extends StatelessWidget {
  final QuranReaderState state;
  final double horizontalPadding;
  final ValueChanged<int> onSetLastRead;

  const QuranReaderScrollView({
    super.key,
    required this.state,
    required this.horizontalPadding,
    required this.onSetLastRead,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranReaderCubit>();
    final surahNum = state.currentSurahNumber;
    final totalVerses = quran.getVerseCount(surahNum);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12.h,
            horizontalPadding,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: SurahHeaderBanner(surahNumber: surahNum),
          ),
        ),
        if (state.isContinuousMode)
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            sliver: SliverToBoxAdapter(
              child: QuranContinuousView(
                surahNumber: surahNum,
                totalVerses: totalVerses,
                fontSize: state.fontSize,
                onAyahTap: onSetLastRead,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            sliver: SliverList.builder(
              itemCount: totalVerses,
              itemBuilder: (context, index) {
                final ayahNum = index + 1;
                final verseText = quran.getVerse(
                  surahNum,
                  ayahNum,
                  verseEndSymbol: false,
                );
                return BlocSelector<QuranReaderCubit, QuranReaderState, bool>(
                  selector: (s) => s.isBookmarked(surahNum, ayahNum),
                  builder: (context, isBookmarked) => QuranAyahTile(
                    surahNumber: surahNum,
                    ayahNumber: ayahNum,
                    verseText: verseText,
                    fontSize: state.fontSize,
                    isBookmarked: isBookmarked,
                    onToggleBookmark: () => cubit.toggleBookmark(ayahNum),
                    onSetLastRead: () => onSetLastRead(ayahNum),
                  ),
                );
              },
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            20.h,
            horizontalPadding,
            30.h,
          ),
          sliver: SliverToBoxAdapter(
            child: SurahNavigationRow(
              surahNumber: surahNum,
              onChangeSurah: cubit.changeSurah,
            ),
          ),
        ),
      ],
    );
  }
}
