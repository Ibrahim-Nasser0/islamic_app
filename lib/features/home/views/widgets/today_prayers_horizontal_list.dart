import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/prayer_time_entry.dart';
import 'prayer_time_card.dart';

/// Adaptive list displaying today's prayers with live completion badge & auto-focus on next prayer.
class TodayPrayersHorizontalList extends StatefulWidget {
  final List<PrayerTimeEntry> prayers;
  final ValueChanged<int>? onPrayerTap;
  final Set<PrayerType> completedPrayers;

  const TodayPrayersHorizontalList({
    super.key,
    required this.prayers,
    this.onPrayerTap,
    this.completedPrayers = const {},
  });

  @override
  State<TodayPrayersHorizontalList> createState() =>
      _TodayPrayersHorizontalListState();
}

class _TodayPrayersHorizontalListState
    extends State<TodayPrayersHorizontalList> {
  final ScrollController _scrollController = ScrollController();
  int _lastFocusedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNextPrayer(animate: false));
  }

  @override
  void didUpdateWidget(covariant TodayPrayersHorizontalList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIdx = widget.prayers.indexWhere((p) => p.isNext);
    if (nextIdx != _lastFocusedIndex && nextIdx >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNextPrayer(animate: true));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToNextPrayer({required bool animate}) {
    if (!mounted || !_scrollController.hasClients) return;
    final nextIdx = widget.prayers.indexWhere((p) => p.isNext);
    if (nextIdx < 0) return;
    _lastFocusedIndex = nextIdx;

    final itemExtent = 98.w + 8.w;
    final viewport = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final rawTarget = (nextIdx * itemExtent) - ((viewport - 98.w) / 2);
    final target = rawTarget.clamp(0.0, maxScroll);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    if (!animate || disableAnim) {
      _scrollController.jumpTo(target);
    } else {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedFard = widget.completedPrayers
        .where((p) => p != PrayerType.sunrise)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SanctuarySectionHeader(
          title: 'today_prayers'.tr(),
          badgeText: 'prayers_progress_badge'.tr(
            namedArgs: {'done': '$completedFard'},
          ),
        ),
        Gap(12.h),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 860) {
              return _buildSingleRowTimeline();
            }
            if (constraints.maxWidth >= 500) {
              return _buildThreeByTwoGrid();
            }
            return _buildHorizontalStrip();
          },
        ),
      ],
    );
  }

  Widget _buildHorizontalStrip() {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(widget.prayers.length, (index) {
          final prayer = widget.prayers[index];
          return Padding(
            padding: EdgeInsetsDirectional.only(
              end: index < widget.prayers.length - 1 ? 8.w : 0,
            ),
            child: PrayerTimeCard(
              prayer: prayer,
              isLogged: widget.completedPrayers.contains(prayer.type),
              onTap: () => widget.onPrayerTap?.call(index),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSingleRowTimeline() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(widget.prayers.length, (idx) {
        final prayer = widget.prayers[idx];
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              end: idx < widget.prayers.length - 1 ? 10 : 0,
            ),
            child: PrayerTimeCard(
              prayer: prayer,
              width: double.infinity,
              isLogged: widget.completedPrayers.contains(prayer.type),
              onTap: () => widget.onPrayerTap?.call(idx),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildThreeByTwoGrid() {
    final rows = <Widget>[];
    for (var i = 0; i < widget.prayers.length; i += 3) {
      final end = (i + 3).clamp(0, widget.prayers.length);
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: end < widget.prayers.length ? 10.h : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(3, (col) {
              final idx = i + col;
              if (idx >= widget.prayers.length) {
                return const Expanded(child: SizedBox.shrink());
              }
              final prayer = widget.prayers[idx];
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: col < 2 ? 10.w : 0),
                  child: PrayerTimeCard(
                    prayer: prayer,
                    width: double.infinity,
                    isLogged: widget.completedPrayers.contains(prayer.type),
                    onTap: () => widget.onPrayerTap?.call(idx),
                  ),
                ),
              );
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
