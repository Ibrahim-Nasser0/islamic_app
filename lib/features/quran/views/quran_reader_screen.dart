import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran;

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_skeleton.dart';
import '../presentation/cubit/quran_reader_cubit.dart';
import '../presentation/cubit/quran_reader_state.dart';
import 'widgets/desktop/quran_reader_desktop_layout.dart';
import 'widgets/quran_reader_app_bar.dart';
import 'widgets/quran_reader_scroll_view.dart';

/// Full-screen Quran Reader supporting Mobile/Tablet single-pane & Desktop Master-Detail Mushaf.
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
      create: (_) => sl<QuranReaderCubit>()
        ..initialize(initialSurahNumber: initialSurahNumber),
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
        final surahName = quran.getSurahNameArabic(state.currentSurahNumber);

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
                : AdaptiveLayoutBuilder.tiered(
                    mobile: AdaptiveTierSlot.all(
                      (ctx, _, spec) => QuranReaderScrollView(
                        state: state,
                        horizontalPadding: spec.horizontalGutter,
                        onSetLastRead: (ayah) =>
                            _onSetLastRead(ctx, cubit, ayah),
                      ),
                    ),
                    tablet: AdaptiveTierSlot.all(
                      (ctx, _, spec) => Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: spec.contentMaxWidth),
                          child: QuranReaderScrollView(
                            state: state,
                            horizontalPadding: spec.horizontalGutter,
                            onSetLastRead: (ayah) =>
                                _onSetLastRead(ctx, cubit, ayah),
                          ),
                        ),
                      ),
                    ),
                    desktop: AdaptiveTierSlot.all(
                      (ctx, _, spec) => QuranReaderDesktopLayout(
                        state: state,
                        spec: spec,
                        onSetLastRead: (ayah) =>
                            _onSetLastRead(ctx, cubit, ayah),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
