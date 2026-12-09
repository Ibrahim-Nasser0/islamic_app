import 'package:flutter/foundation.dart';

import '../../data/datasources/tasbeeh_local_data_source.dart';
import '../../data/repositories/tasbeeh_repository_impl.dart';
import '../../domain/entities/tasbeeh_defaults.dart';
import '../../domain/entities/wird_item.dart';
import '../../domain/repositories/tasbeeh_repository.dart';
import 'tasbeeh_state.dart';

/// Pure helper functions for Daily Wird state calculations and mutations.
class TasbeehWirdHelpers {
  const TasbeehWirdHelpers._();

  static TasbeehRepository? resolveRepository({
    TasbeehRepository? repository,
    TasbeehLocalDataSource? localDs,
  }) =>
      repository ??
      (localDs != null ? TasbeehRepositoryImpl(localDataSource: localDs) : null);

  static TasbeehState buildInitialState(TasbeehRepository? repository) {
    if (repository == null) {
      return const TasbeehState(
        items: TasbeehDefaults.defaultAzkar,
        wirdItems: TasbeehDefaults.defaultWird,
      );
    }
    return repository.loadSnapshot().fold(
      (failure) {
        debugPrint('[TasbeehWirdHelpers] Initial snapshot failed: ${failure.message}');
        return const TasbeehState(
          items: TasbeehDefaults.defaultAzkar,
          wirdItems: TasbeehDefaults.defaultWird,
        );
      },
      (snap) => TasbeehState(
        items: snap.items,
        selectedIndex: snap.selectedIndex,
        target: snap.target,
        lifetimeTotal: snap.lifetimeTotal,
        feedbackMode: snap.feedbackMode,
        wirdItems: snap.wirdItems,
        activeWirdIndex: snap.activeWirdIndex,
        isWirdCompleted: areAllEnabledDone(snap.wirdItems),
      ),
    );
  }

  static TasbeehSnapshot toSnapshot(TasbeehState next) => TasbeehSnapshot(
        selectedIndex: next.selectedIndex,
        target: next.target,
        lifetimeTotal: next.lifetimeTotal,
        feedbackMode: next.feedbackMode,
        items: next.items,
        wirdItems: next.wirdItems,
        activeWirdIndex: next.activeWirdIndex,
      );

  static Future<void> persistSnapshot(
    TasbeehRepository repo,
    TasbeehState next,
  ) async {
    final result = await repo.saveSnapshot(toSnapshot(next));
    result.fold(
      (failure) => debugPrint('[TasbeehCubit] Save failed: ${failure.message}'),
      (_) {},
    );
  }

  static TasbeehState? buildIncrementedWirdState(
    TasbeehState state, {
    required void Function(bool milestone) onFeedback,
  }) {
    final active = state.activeWirdItem;
    if (active == null) return null;
    final activeIdx = state.wirdItems.indexOf(active);
    if (activeIdx < 0) return null;
    final newCount = active.currentCount + 1;
    onFeedback(newCount >= active.targetCount);
    final updated = List<WirdItem>.from(state.wirdItems);
    updated[activeIdx] = active.copyWith(currentCount: newCount);
    final allDone = areAllEnabledDone(updated);
    final nextIndex = (newCount >= active.targetCount) && !allDone
        ? resolveNextWirdIndex(updated, activeIdx)
        : activeIdx;
    return state.copyWith(
      wirdItems: updated,
      activeWirdIndex: nextIndex,
      isWirdCompleted: allDone,
      sessionTotal: state.sessionTotal + 1,
      lifetimeTotal: state.lifetimeTotal + 1,
    );
  }

  static TasbeehState? buildDecrementedWirdState(
    TasbeehState state, {
    required VoidCallback onFeedback,
  }) {
    final active = state.activeWirdItem;
    if (active == null || active.currentCount <= 0) return null;
    final activeIdx = state.wirdItems.indexOf(active);
    if (activeIdx < 0) return null;
    onFeedback();
    final updated = List<WirdItem>.from(state.wirdItems);
    updated[activeIdx] = active.copyWith(currentCount: active.currentCount - 1);
    return state.copyWith(
      wirdItems: updated,
      isWirdCompleted: false,
      sessionTotal: (state.sessionTotal - 1).clamp(0, 1 << 30),
      lifetimeTotal: (state.lifetimeTotal - 1).clamp(0, 1 << 30),
    );
  }

  static bool areAllEnabledDone(List<WirdItem> items) {
    final enabled = items.where((i) => i.isEnabled).toList();
    return enabled.isNotEmpty && enabled.every((i) => i.isCompleted);
  }

  static int resolveNextWirdIndex(List<WirdItem> items, int currentIdx) {
    if (items.isEmpty) return 0;
    if (currentIdx >= 0 &&
        currentIdx < items.length &&
        items[currentIdx].isEnabled &&
        !items[currentIdx].isCompleted) {
      return currentIdx;
    }
    for (var i = 1; i <= items.length; i++) {
      final candidate = (currentIdx + i) % items.length;
      if (items[candidate].isEnabled && !items[candidate].isCompleted) {
        return candidate;
      }
    }
    final firstEnabled = items.indexWhere((i) => i.isEnabled);
    return firstEnabled >= 0 ? firstEnabled : 0;
  }

  static List<WirdItem> toggleItem(
    List<WirdItem> items,
    String id,
    bool enabled,
  ) =>
      items.map((i) => i.id == id ? i.copyWith(isEnabled: enabled) : i).toList();

  static List<WirdItem> updateTarget(
    List<WirdItem> items,
    String id,
    int target,
  ) =>
      items
          .map((i) => i.id == id ? i.copyWith(targetCount: target) : i)
          .toList();

  static List<WirdItem> setAllTargets(List<WirdItem> items, int target) =>
      items.map((i) => i.copyWith(targetCount: target)).toList();

  static List<WirdItem> addCustom(
    List<WirdItem> items,
    String text,
    int target,
  ) =>
      List<WirdItem>.from(items)
        ..add(WirdItem(
          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
          arabicText: text.trim(),
          targetCount: target,
        ));
}
