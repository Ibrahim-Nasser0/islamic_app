import 'tasbeeh_feedback_mode.dart';
import 'tasbeeh_item.dart';
import 'wird_item.dart';

/// Persisted snapshot of Tasbeeh counters, preferences, and Daily Wird progress.
class TasbeehSnapshot {
  final int selectedIndex;
  final int target;
  final int lifetimeTotal;
  final TasbeehFeedbackMode feedbackMode;
  final List<TasbeehItem> items;
  final List<WirdItem> wirdItems;
  final int activeWirdIndex;

  const TasbeehSnapshot({
    required this.selectedIndex,
    required this.target,
    required this.lifetimeTotal,
    required this.feedbackMode,
    required this.items,
    required this.wirdItems,
    required this.activeWirdIndex,
  });
}
