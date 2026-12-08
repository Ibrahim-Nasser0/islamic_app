import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/dua_item.dart';
import '../../domain/repositories/duas_repository.dart';
import 'duas_state.dart';

class DuasCubit extends Cubit<DuasState> {
  final DuasRepository _repository;

  DuasCubit({required DuasRepository repository})
      : _repository = repository,
        super(const DuasState());

  Future<void> loadDuas({String? initialCategoryId}) async {
    emit(state.copyWith(
      isLoading: true,
      selectedCategoryId: initialCategoryId ?? state.selectedCategoryId,
    ));

    final duasRes = await _repository.getAllDuas();
    final favRes = await _repository.getFavoriteIds();

    if (isClosed) return;

    duasRes.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (duas) {
        final favs = favRes.fold((_) => <String>{}, (ids) => ids);
        emit(state.copyWith(
          allDuas: duas,
          favoriteIds: favs,
          isLoading: false,
        ));
      },
    );
  }

  void setTab(int index) {
    if (index == state.selectedTab) return;
    emit(state.copyWith(selectedTab: index));
  }

  void selectCategory(String categoryId) {
    if (categoryId == state.selectedCategoryId) return;
    emit(state.copyWith(selectedCategoryId: categoryId));
  }

  void updateSearchQuery(String query) {
    if (query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> toggleFavorite(String duaId) async {
    final prev = Set<String>.from(state.favoriteIds);
    final optimistic = Set<String>.from(prev);
    if (optimistic.contains(duaId)) {
      optimistic.remove(duaId);
    } else {
      optimistic.add(duaId);
    }
    emit(state.copyWith(favoriteIds: optimistic));

    final res = await _repository.toggleFavorite(duaId);
    res.fold(
      (failure) {
        debugPrint('[DuasCubit] toggleFavorite failed: ${failure.message}');
        if (!isClosed) emit(state.copyWith(favoriteIds: prev));
      },
      (_) {},
    );
  }

  void tapCounter(DuaItem item) {
    final current = state.remainingFor(item);
    final nextMap = Map<String, int>.from(state.sessionRemainingCounts);
    nextMap[item.id] = current > 1 ? current - 1 : item.recommendedCount;
    emit(state.copyWith(sessionRemainingCounts: nextMap));
  }
}
