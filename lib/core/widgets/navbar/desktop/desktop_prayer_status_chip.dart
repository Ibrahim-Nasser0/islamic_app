import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../features/home/presentation/cubit/prayer_times_cubit.dart';
import '../../../../features/home/presentation/cubit/prayer_times_state.dart';
import '../../../utils/extensions.dart';
import '../../../utils/haptics.dart';

/// Minute-precision ambient Next-Prayer pill displayed in Desktop Top Navbar
/// when browsing non-Home tabs so prayer awareness stays present without 1Hz rebuilds.
class DesktopPrayerStatusChip extends StatelessWidget {
  final VoidCallback? onTapHome;

  const DesktopPrayerStatusChip({super.key, this.onTapHome});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerTimesCubit?>();
    if (cubit == null) return const SizedBox.shrink();

    final isAr = context.locale.languageCode == 'ar';
    final appColors = context.appColors;

    return BlocSelector<PrayerTimesCubit, PrayerTimesState,
        ({String name, String hm, IconData icon})?>(
      bloc: cubit,
      selector: (state) {
        if (state is! PrayerTimesLoaded) return null;
        final next = state.schedule.nextPrayer;
        final rem = state.remainingDuration;
        final mins = rem.inMinutes < 0 ? 0 : rem.inMinutes;
        final hh = (mins ~/ 60).toString().padLeft(2, '0');
        final mm = (mins % 60).toString().padLeft(2, '0');
        return (
          name: isAr ? next.nameAr : next.nameEn,
          hm: '$hh:$mm',
          icon: next.icon,
        );
      },
      builder: (context, info) {
        if (info == null) return const SizedBox.shrink();
        final text = '${info.name} • ${info.hm}';

        return Semantics(
          button: onTapHome != null,
          label: text,
          child: Tooltip(
            message: 'nav_return_home_tooltip'.tr(),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                hoverColor: appColors.accentGold.withValues(alpha: 0.08),
                onTap: onTapHome == null
                    ? null
                    : () {
                        AppHaptics.selection();
                        onTapHome!();
                      },
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: appColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: appColors.accentGold.withValues(alpha: 0.34),
                      width: 0.85,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(info.icon, size: 14, color: appColors.accentGold),
                      const Gap(6),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: appColors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
