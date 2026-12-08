import 'package:equatable/equatable.dart';

import '../../domain/entities/dua_item.dart';

class DuasState extends Equatable {
  final List<DuaItem> allDuas;
  final Set<String> favoriteIds;
  final int selectedTab; // 0 = All, 1 = Favorites
  final String selectedCategoryId;
  final String searchQuery;
  final Map<String, int> sessionRemainingCounts;
  final bool isLoading;
  final String? errorMessage;

  const DuasState({
    this.allDuas = const [],
    this.favoriteIds = const {},
    this.selectedTab = 0,
    this.selectedCategoryId = 'all',
    this.searchQuery = '',
    this.sessionRemainingCounts = const {},
    this.isLoading = true,
    this.errorMessage,
  });

  int remainingFor(DuaItem item) =>
      sessionRemainingCounts[item.id] ?? item.recommendedCount;

  List<DuaItem> get filteredDuas {
    final normalizedQuery = normalizeArabicForSearch(searchQuery);
    return allDuas.where((item) {
      if (selectedTab == 1 && !favoriteIds.contains(item.id)) {
        return false;
      }
      if (selectedCategoryId != 'all' &&
          item.categoryId != selectedCategoryId) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      final haystack = [
        normalizeArabicForSearch(item.arabicText),
        normalizeArabicForSearch(item.titleAr),
        normalizeArabicForSearch(item.fadlAr),
        normalizeArabicForSearch(item.referenceAr),
        item.titleEn.toLowerCase(),
        item.fadlEn.toLowerCase(),
        item.referenceEn.toLowerCase(),
      ].join(' ');
      return haystack.contains(normalizedQuery);
    }).toList();
  }

  DuasState copyWith({
    List<DuaItem>? allDuas,
    Set<String>? favoriteIds,
    int? selectedTab,
    String? selectedCategoryId,
    String? searchQuery,
    Map<String, int>? sessionRemainingCounts,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DuasState(
      allDuas: allDuas ?? this.allDuas,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      selectedTab: selectedTab ?? this.selectedTab,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      sessionRemainingCounts:
          sessionRemainingCounts ?? this.sessionRemainingCounts,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        allDuas,
        favoriteIds,
        selectedTab,
        selectedCategoryId,
        searchQuery,
        sessionRemainingCounts,
        isLoading,
        errorMessage,
      ];
}

/// Strips Arabic diacritics/tatweel and unifies Alef/Ya forms for forgiving search.
String normalizeArabicForSearch(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
}
