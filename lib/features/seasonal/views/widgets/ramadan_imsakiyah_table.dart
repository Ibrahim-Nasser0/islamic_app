import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/seasonal_entities.dart';

/// Full 29/30-day Ramadan Imsakiya schedule highlighting today and odd Laylat al-Qadr nights.
class RamadanImsakiyahTable extends StatelessWidget {
  final List<RamadanImsakiyahDay> days;
  final int activeRamadanDay;

  const RamadanImsakiyahTable({
    super.key,
    required this.days,
    required this.activeRamadanDay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final locale = context.locale.languageCode;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: appColors.cardBorder, width: 0.85),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.w.clamp(10.0, 18.0),
              vertical: 10.h.clamp(8.0, 14.0),
            ),
            decoration: BoxDecoration(
              color: appColors.surfaceSubtle,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18.r.clamp(14.0, 22.0))),
            ),
            child: Row(
              children: [
                _HeaderCell('ramadan_col_day'.tr(), flex: 3),
                _HeaderCell('ramadan_imsak_label'.tr(), flex: 3),
                _HeaderCell('ramadan_fajr_label'.tr(), flex: 3),
                _HeaderCell('ramadan_iftar_label'.tr(), flex: 3),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: appColors.cardBorder.withValues(alpha: 0.55),
            ),
            itemBuilder: (context, idx) {
              final d = days[idx];
              final isToday = d.ramadanDay == activeRamadanDay;
              final dateLabel = DateFormat('d/M', locale).format(d.gregorianDate);
              final rowTint = isToday
                  ? theme.colorScheme.primary.withValues(alpha: 0.10)
                  : (d.isOddNight
                      ? appColors.accentGold.withValues(alpha: 0.06)
                      : Colors.transparent);

              return Container(
                color: rowTint,
                padding: EdgeInsets.symmetric(
                  horizontal: 12.w.clamp(10.0, 18.0),
                  vertical: 10.h.clamp(8.0, 13.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Text(
                            '${d.ramadanDay}',
                            style: TextStyle(
                              fontSize: 12.5.sp.clamp(11.5, 14.5),
                              fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
                              color: isToday
                                  ? theme.colorScheme.primary
                                  : appColors.textPrimary,
                            ),
                          ),
                          if (d.isOddNight) ...[
                            Gap(3.w.clamp(2.0, 5.0)),
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 11.sp.clamp(10.0, 14.0),
                              color: appColors.accentGold,
                            ),
                          ],
                          Gap(4.w.clamp(3.0, 6.0)),
                          Expanded(
                            child: Text(
                              dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.sp.clamp(9.5, 12.0),
                                color: appColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _TimeCell(
                      DateFormat('hh:mm', locale).format(d.imsak),
                      highlight: isToday,
                    ),
                    _TimeCell(
                      DateFormat('hh:mm', locale).format(d.fajr),
                      highlight: isToday,
                    ),
                    _TimeCell(
                      DateFormat('hh:mm', locale).format(d.maghrib),
                      highlight: isToday || d.isOddNight,
                      isIftar: true,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.sp.clamp(10.0, 13.0),
          fontWeight: FontWeight.w700,
          color: context.appColors.textSecondary,
        ),
      ),
    );
  }
}

class _TimeCell extends StatelessWidget {
  final String text;
  final bool highlight;
  final bool isIftar;

  const _TimeCell(this.text, {this.highlight = false, this.isIftar = false});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Expanded(
      flex: 3,
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp.clamp(11.0, 14.0),
          fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
          color: isIftar && highlight ? appColors.accentGold : appColors.textPrimary,
        ),
      ),
    );
  }
}
