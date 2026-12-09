import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/repositories/onboarding_repository.dart';

/// Immutable UI state for Onboarding page progression and completion.
class OnboardingState extends Equatable {
  final int currentPage;
  final bool isCompleted;

  const OnboardingState({
    this.currentPage = 0,
    this.isCompleted = false,
  });

  OnboardingState copyWith({int? currentPage, bool? isCompleted}) =>
      OnboardingState(
        currentPage: currentPage ?? this.currentPage,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  @override
  List<Object?> get props => [currentPage, isCompleted];
}

/// Cubit managing Onboarding slide index and completion persistence.
class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingRepository _repository;

  OnboardingCubit({required OnboardingRepository repository})
      : _repository = repository,
        super(const OnboardingState());

  void setPage(int page) {
    if (page == state.currentPage) return;
    emit(state.copyWith(currentPage: page));
  }

  Future<void> completeOnboarding() async {
    final res = await _repository.completeOnboarding();
    res.fold(
      (f) => debugPrint('[OnboardingCubit] completeOnboarding failed: ${f.message}'),
      (_) {},
    );
    if (!isClosed) emit(state.copyWith(isCompleted: true));
  }
}
