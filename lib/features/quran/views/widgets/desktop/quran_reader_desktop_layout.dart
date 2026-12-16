import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:quran/quran.dart' as quran;

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../presentation/cubit/quran_reader_cubit.dart';
import '../../../presentation/cubit/quran_reader_state.dart';
import '../quran_reader_scroll_view.dart';

/// Desktop (>= 1024 dp) Master-Detail Mushaf Reader: 114-Surah Sidebar + Wide Reading Canvas.
class QuranReaderDesktopLayout extends StatelessWidget {
  final QuranReaderState state;
  final ResponsiveSpec spec;
  final ValueChanged<int> onSetLastRead;

  const QuranReaderDesktopLayout({
    super.key,
    required this.state,
    required this.spec,
    required this.onSetLastRead,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final cubit = context.read<QuranReaderCubit>();
    final isAr = context.locale.languageCode == 'ar';
    final sidebarWidth = spec.tierValue<double>(sm: 260, md: 280, lg: 300, xl: 320);

    return Row(
      children: [
        Container(
          width: sidebarWidth,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: BorderDirectional(
              end: BorderSide(color: appColors.cardBorder, width: 0.9),
            ),
          ),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            itemCount: 114,
            itemBuilder: (_, index) {
              final num = index + 1;
              final active = num == state.currentSurahNumber;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: active ? appColors.navActivePillBg : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: active
                          ? appColors.accentGold.withValues(alpha: 0.42)
                          : Colors.transparent,
                      width: 0.85,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      AppHaptics.selection();
                      cubit.changeSurah(num);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '$num',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: active ? appColors.accentGold : appColors.textMuted,
                              ),
                            ),
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              isAr
                                  ? quran.getSurahNameArabic(num)
                                  : quran.getSurahName(num),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: active ? FontWeight.bold : FontWeight.w500,
                                color: active ? appColors.accentGold : appColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${quran.getVerseCount(num)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: appColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: QuranReaderScrollView(
                state: state,
                horizontalPadding: spec.horizontalGutter,
                onSetLastRead: onSetLastRead,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
