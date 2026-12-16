import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/haptics.dart';
import '../../../../worship_stats/domain/entities/worship_dashboard_summary.dart';
import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';

/// Compact 7-day weekly prayer intensity strip with optional consecutive streak badge.
class HeroWeeklyPrayerStrip extends StatelessWidget {
  final DesktopHeroTelemetry telemetry;
  final DayAtmosphere atmosphere;
  final bool compactLabels;
  final VoidCallback? onTap;

  const HeroWeeklyPrayerStrip({
    super.key,
    required this.telemetry,
    required this.atmosphere,
    this.compactLabels = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final lang = context.locale.languageCode;
    final ratioText = '${telemetry.weeklyPrayersDone}/${telemetry.weeklyExpectedPrayers}';

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_view_week_rounded, size: 13, color: accent),
              const Gap(4),
              Expanded(
                child: Text(
                  'hero_weekly_prayers_label'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ),
              if (telemetry.currentStreak > 0 && !compactLabels) ...[
                _StreakBadge(days: telemetry.currentStreak, accent: accent),
                const Gap(5),
              ],
              Text(
                ratioText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withValues(alpha: 0.92),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const Gap(8),
          _SevenDayBarsRow(days: telemetry.weeklyDays, accent: accent, lang: lang),
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap!();
        },
        borderRadius: BorderRadius.circular(14),
        child: content,
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int days;
  final Color accent;
  const _StreakBadge({required this.days, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1.5),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: accent.withValues(alpha: 0.42), width: 0.65),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 10, color: accent),
            const Gap(2),
            Text(
              'hero_streak_compact'.tr(namedArgs: {'days': '$days'}),
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: accent, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ),
      );
}

class _SevenDayBarsRow extends StatelessWidget {
  final List<WorshipDailyActivity> days;
  final Color accent;
  final String lang;
  const _SevenDayBarsRow({required this.days, required this.accent, required this.lang});

  @override
  Widget build(BuildContext context) {
    final slice = days.length >= 7 ? days.sublist(days.length - 7) : _fallbackLastSevenDays(days);
    return Row(
      children: List.generate(slice.length, (i) {
        final item = slice[i];
        final isToday = i == slice.length - 1;
        final done = item.prayersDone.clamp(0, 5);
        final isFull = done >= 5;
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 22,
                width: 10,
                padding: const EdgeInsets.all(1.2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: isToday ? accent.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.14), width: isToday ? 1.0 : 0.6),
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: done == 0 ? 0.14 : (done / 5.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: done == 0 ? Colors.white.withValues(alpha: 0.16) : (isFull ? accent : accent.withValues(alpha: 0.45 + done * 0.10)),
                    ),
                  ),
                ),
              ),
              const Gap(3),
              Text(
                _weekdayShort(item.date, lang),
                maxLines: 1,
                style: TextStyle(fontSize: 9, fontWeight: isToday ? FontWeight.w800 : FontWeight.w500, color: isToday ? accent : Colors.white.withValues(alpha: 0.65)),
              ),
            ],
          ),
        );
      }),
    );
  }

  static List<WorshipDailyActivity> _fallbackLastSevenDays(List<WorshipDailyActivity> seed) {
    if (seed.isNotEmpty) return seed;
    final now = DateTime.now();
    return List.generate(7, (idx) => WorshipDailyActivity(date: now.subtract(Duration(days: 6 - idx)), prayersDone: 0));
  }

  static String _weekdayShort(DateTime date, String lang) {
    if (lang == 'ar') {
      return switch (date.weekday) {
        DateTime.saturday => 'س', DateTime.sunday => 'ح', DateTime.monday => 'ن',
        DateTime.tuesday => 'ث', DateTime.wednesday => 'ر', DateTime.thursday => 'خ',
        DateTime.friday => 'ج', _ => '',
      };
    }
    return DateFormat('E', 'en').format(date).substring(0, 1);
  }
}
