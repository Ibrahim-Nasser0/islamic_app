import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../hadith/domain/entities/daily_hadith_entry.dart';
import '../../../hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../hadith/presentation/cubit/daily_hadith_state.dart';
import '../../../hadith/views/widgets/hadith_grade_badge.dart';

/// Illuminated Manuscript folio card showcasing one random Sahih Hadith daily.
class DailyHadithHighlightCard extends StatelessWidget {
  const DailyHadithHighlightCard({super.key});

  String _bookTitleKey(String bookId) => switch (bookId) {
        'bukhari' || 'sahih_bukhari' => 'sahih_bukhari',
        'muslim' || 'sahih_muslim' => 'sahih_muslim',
        'riyad' || 'riyad_assalihin' => 'riyad_assalihin',
        _ => 'nawawi_forty',
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DailyHadithCubit, DailyHadithState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading || prev.entry != curr.entry,
      builder: (context, state) {
        if (state.isLoading && state.entry == null) {
          return CustomSkeleton(height: 196.h, borderRadius: 20);
        }
        return _buildCard(context, state.entry);
      },
    );
  }

  Widget _buildCard(BuildContext context, DailyHadithEntry? entry) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    final hadithText =
        entry != null ? '« ${entry.hadith.arabicText} »' : 'daily_hadith_text'.tr();
    final narratorText =
        entry != null ? entry.hadith.narrator : 'narrated_by_bukhari_muslim'.tr();
    final bookStamp = entry != null
        ? '${_bookTitleKey(entry.bookId).tr()} • ${entry.hadith.number}'
        : null;

    void openDetail() {
      if (entry == null) return;
      AppHaptics.light();
      AppRouter.navigateTo(context, Routes.hadithDetail, arguments: {'hadith': entry.hadith});
    }

    return SanctuaryEditorialCard(
      title: 'hadith_of_the_day'.tr(),
      badgeText: bookStamp,
      headerTrailing: _ShuffleIconButton(
        onTap: () => context.read<DailyHadithCubit>().shuffleHadith(),
      ),
      onCardTap: entry == null ? null : openDetail,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: disableAnim ? Duration.zero : const Duration(milliseconds: 220),
            child: IntrinsicHeight(
              key: ValueKey<String>(hadithText),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 3.w,
                    decoration: BoxDecoration(
                      color: appColors.accentGold.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: Text(
                      hadithText,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.quranAyah.copyWith(
                        fontSize: 16.5.sp.clamp(15.0, 21.0),
                        height: 1.72,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gap(10.h),
          Row(
            children: [
              Icon(Icons.record_voice_over_rounded, size: 13.sp.clamp(12.0, 16.0), color: appColors.accentGold),
              Gap(6.w),
              Expanded(
                child: Text(
                  narratorText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp.clamp(10.5, 14.0),
                    fontWeight: FontWeight.w600,
                    color: appColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      footerLeading: entry == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: HadithGradeBadge(hadith: entry.hadith, compact: true),
            ),
      footerCtaLabel: entry == null ? null : 'hadith_read_more'.tr(),
      onFooterCtaTap: entry == null ? null : openDetail,
    );
  }
}

class _ShuffleIconButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ShuffleIconButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Semantics(
      button: true,
      label: 'hadith_shuffle_tooltip'.tr(),
      child: Tooltip(
        message: 'hadith_shuffle_tooltip'.tr(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              onTap();
            },
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  width: 32.w.clamp(30.0, 38.0),
                  height: 32.w.clamp(30.0, 38.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: appColors.accentGold.withValues(alpha: 0.14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.autorenew_rounded, size: 16.sp.clamp(15.0, 20.0), color: appColors.accentGold),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
