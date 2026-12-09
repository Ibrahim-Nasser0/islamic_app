import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran;

import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/quran_reader_cubit.dart';
import '../presentation/cubit/quran_reader_state.dart';
import 'widgets/quran_ayah_tile.dart';
import 'widgets/quran_continuous_view.dart';
import 'widgets/quran_reader_app_bar.dart';
import 'widgets/surah_header_banner.dart';
import 'widgets/surah_navigation_row.dart';

/// Full-screen Quran Reader supporting lazy Ayah-by-Ayah & Continuous Mushaf modes via [QuranReaderCubit].
class QuranReaderScreen extends StatelessWidget {
  final int initialSurahNumber;
  final int initialAyah;

  const QuranReaderScreen({
    super.key,
    required this.initialSurahNumber,
    this.initialAyah = 1,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<QuranReaderCubit>()..initialize(initialSurahNumber: initialSurahNumber),
      child: const _QuranReaderBody(),
    );
  }
}

class _QuranReaderBody extends StatelessWidget {
  const _QuranReaderBody();

  Future<void> _onSetLastRead(
    BuildContext context,
    QuranReaderCubit cubit,
    int ayahNum,
  ) async {
    final saved = await cubit.saveLastRead(ayahNum);
    if (!context.mounted || !saved) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'last_read_saved'.tr(namedArgs: {'ayah': '$ayahNum'}),
          textAlign: TextAlign.center,
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranReaderCubit, QuranReaderState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading ||
          prev.currentSurahNumber != curr.currentSurahNumber ||
          prev.fontSize != curr.fontSize ||
          prev.isContinuousMode != curr.isContinuousMode,
      builder: (context, state) {
        final cubit = context.read<QuranReaderCubit>();
        final surahNum = state.currentSurahNumber;
        final totalVerses = quran.getVerseCount(surahNum);
        final surahName = quran.getSurahNameArabic(surahNum);

        return Scaffold(
          appBar: QuranReaderAppBar(
            title: 'surah_header_title'.tr(namedArgs: {'name': surahName}),
            fontSize: state.fontSize,
            isContinuousMode: state.isContinuousMode,
            onToggleMode: cubit.toggleReadingMode,
            onIncreaseFont: cubit.increaseFontSize,
            onDecreaseFont: cubit.decreaseFontSize,
          ),
          body: SafeArea(
            child: state.isLoading
                ? Padding(
                    padding: EdgeInsets.all(16.r),
                    child: CustomSkeleton(height: 360.h, borderRadius: 18),
                  )
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                        sliver: SliverToBoxAdapter(
                          child: SurahHeaderBanner(surahNumber: surahNum),
                        ),
                      ),
                      if (state.isContinuousMode)
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          sliver: SliverToBoxAdapter(
                            child: QuranContinuousView(
                              surahNumber: surahNum,
                              totalVerses: totalVerses,
                              fontSize: state.fontSize,
                              onAyahTap: (ayah) =>
                                  _onSetLastRead(context, cubit, ayah),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          sliver: SliverList.builder(
                            itemCount: totalVerses,
                            itemBuilder: (context, index) {
                              final ayahNum = index + 1;
                              final verseText = quran.getVerse(
                                surahNum,
                                ayahNum,
                                verseEndSymbol: false,
                              );
                              return BlocSelector<QuranReaderCubit,
                                  QuranReaderState, bool>(
                                selector: (s) => s.isBookmarked(surahNum, ayahNum),
                                builder: (context, isBookmarked) => QuranAyahTile(
                                  surahNumber: surahNum,
                                  ayahNumber: ayahNum,
                                  verseText: verseText,
                                  fontSize: state.fontSize,
                                  isBookmarked: isBookmarked,
                                  onToggleBookmark: () =>
                                      cubit.toggleBookmark(ayahNum),
                                  onSetLastRead: () =>
                                      _onSetLastRead(context, cubit, ayahNum),
                                ),
                              );
                            },
                          ),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 30.h),
                        sliver: SliverToBoxAdapter(
                          child: SurahNavigationRow(
                            surahNumber: surahNum,
                            onChangeSurah: cubit.changeSurah,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
