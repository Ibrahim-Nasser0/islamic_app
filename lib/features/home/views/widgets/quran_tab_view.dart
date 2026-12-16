import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/dialogs.dart';
import '../../../quran/domain/entities/quran_bookmark.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/views/widgets/desktop/quran_desktop_tab_layout.dart';
import '../../../quran/views/widgets/mobile/quran_mobile_tab_layout.dart';
import '../../../quran/views/widgets/tablet/quran_tablet_tab_layout.dart';

/// Tab 1: Holy Quran Overview delegating cleanly to Mobile, Tablet, and Desktop layouts.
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
      arguments: {'surahNumber': surahNumber, 'initialAyah': ayahNumber ?? 1},
    ).then((_) {
      if (context.mounted) context.read<QuranCubit>().loadQuranData();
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
    return AdaptiveLayoutBuilder.tiered(
      mobile: AdaptiveTierSlot.all(
        (ctx, _, spec) => QuranMobileTabLayout(
          spec: spec,
          onOpenReader: ({required surahNumber, ayahNumber}) =>
              _openReader(ctx, surahNumber: surahNumber, ayahNumber: ayahNumber),
          onConfirmRemoveBookmark: (b) => _confirmRemoveBookmark(ctx, b),
        ),
      ),
      tablet: AdaptiveTierSlot.all(
        (ctx, _, spec) => QuranTabletTabLayout(
          spec: spec,
          onOpenReader: ({required surahNumber, ayahNumber}) =>
              _openReader(ctx, surahNumber: surahNumber, ayahNumber: ayahNumber),
          onConfirmRemoveBookmark: (b) => _confirmRemoveBookmark(ctx, b),
        ),
      ),
      desktop: AdaptiveTierSlot.all(
        (ctx, _, spec) => QuranDesktopTabLayout(
          spec: spec,
          onOpenReader: ({required surahNumber, ayahNumber}) =>
              _openReader(ctx, surahNumber: surahNumber, ayahNumber: ayahNumber),
          onConfirmRemoveBookmark: (b) => _confirmRemoveBookmark(ctx, b),
        ),
      ),
    );
  }
}
