import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/widgets/custom_segmented_control.dart';
import '../../../domain/entities/quran_bookmark.dart';
import '../../../presentation/cubit/quran_cubit.dart';
import '../../../presentation/cubit/quran_state.dart';
import '../quran_collection_grid.dart';
import '../quran_last_read_card.dart';
import '../quran_search_field.dart';

/// Tablet (600 – 1023 dp) Quran layout with 2–3 column Surah/Juz/Bookmark grid.
class QuranTabletTabLayout extends StatelessWidget {
  final ResponsiveSpec spec;
  final QuranOpenReaderCallback onOpenReader;
  final ValueChanged<QuranBookmark> onConfirmRemoveBookmark;

  const QuranTabletTabLayout({
    super.key,
    required this.spec,
    required this.onOpenReader,
    required this.onConfirmRemoveBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranCubit>();
    final cols = spec.tierValue<int>(sm: 2, md: 2, lg: 2, xl: 3, xxl: 3);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 16.h, bottom: context.bottomNavClearance()),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocSelector<QuranCubit, QuranState, QuranBookmark?>(
              selector: (s) => s.lastRead,
              builder: (_, lastRead) => QuranLastReadCard(
                lastRead: lastRead,
                onResume: () => onOpenReader(
                  surahNumber: lastRead?.surahNumber ?? 18,
                  ayahNumber: lastRead?.ayahNumber ?? 1,
                ),
              ),
            ),
            Gap(16.h),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: QuranSearchField(onChanged: cubit.search),
                ),
                const Gap(14),
                Expanded(
                  flex: 6,
                  child: BlocBuilder<QuranCubit, QuranState>(
                    buildWhen: (p, c) =>
                        p.currentTab != c.currentTab ||
                        p.bookmarks.length != c.bookmarks.length,
                    builder: (_, state) => CustomSegmentedControl(
                      options: [
                        '${"surahs".tr()} (114)',
                        '${"ajzaa".tr()} (30)',
                        '${"bookmarks".tr()} (${state.bookmarks.length})',
                      ],
                      selectedIndex: state.currentTab.index,
                      onValueChanged: (i) => cubit.setTab(QuranTab.values[i]),
                    ),
                  ),
                ),
              ],
            ),
            Gap(16.h),
            BlocBuilder<QuranCubit, QuranState>(
              buildWhen: (p, c) =>
                  p.currentTab != c.currentTab ||
                  p.filteredSurahs != c.filteredSurahs ||
                  p.ajzaa != c.ajzaa ||
                  p.bookmarks != c.bookmarks,
              builder: (_, state) => QuranCollectionGrid(
                state: state,
                columns: cols,
                onOpenReader: onOpenReader,
                onConfirmRemoveBookmark: onConfirmRemoveBookmark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
