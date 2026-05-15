import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock/mock_searches.dart';
import '../../../shared/models/product.dart';
import '../../products/providers/product_providers.dart';
import '../../vendors/providers/vendor_provider.dart';
import '../../../core/mock/mock_seed_data.dart';

enum SearchSort { relevance, priceLow, priceHigh, rating, distance }

enum SearchViewMode { grid, list }

class SearchState {
  const SearchState({
    required this.query,
    required this.selectedCategoryId,
    required this.selectedVendorId,
    required this.sort,
    required this.viewMode,
    required this.onlyInStock,
    required this.quickDeliveryOnly,
    required this.recentSearches,
  });

  final String query;
  final String? selectedCategoryId;
  final String? selectedVendorId;
  final SearchSort sort;
  final SearchViewMode viewMode;
  final bool onlyInStock;
  final bool quickDeliveryOnly;
  final List<String> recentSearches;

  SearchState copyWith({
    String? query,
    String? selectedCategoryId,
    String? selectedVendorId,
    SearchSort? sort,
    SearchViewMode? viewMode,
    bool? onlyInStock,
    bool? quickDeliveryOnly,
    List<String>? recentSearches,
    bool clearCategory = false,
    bool clearVendor = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      selectedCategoryId: clearCategory ? null : selectedCategoryId ?? this.selectedCategoryId,
      selectedVendorId: clearVendor ? null : selectedVendorId ?? this.selectedVendorId,
      sort: sort ?? this.sort,
      viewMode: viewMode ?? this.viewMode,
      onlyInStock: onlyInStock ?? this.onlyInStock,
      quickDeliveryOnly: quickDeliveryOnly ?? this.quickDeliveryOnly,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() {
    return const SearchState(
      query: '',
      selectedCategoryId: null,
      selectedVendorId: null,
      sort: SearchSort.relevance,
      viewMode: SearchViewMode.grid,
      onlyInStock: false,
      quickDeliveryOnly: false,
      recentSearches: mockRecentSearches,
    );
  }

  void setQuery(String value) {
    state = state.copyWith(query: value);
  }

  void commitSearch([String? value]) {
    final query = (value ?? state.query).trim();
    if (query.isEmpty) {
      return;
    }
    final updated = [...state.recentSearches]
      ..remove(query)
      ..insert(0, query);
    state = state.copyWith(query: query, recentSearches: updated.take(6).toList());
  }

  void selectCategory(String? categoryId) {
    state = categoryId == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(selectedCategoryId: categoryId);
  }

  void selectVendor(String? vendorId) {
    state = vendorId == null
        ? state.copyWith(clearVendor: true)
        : state.copyWith(selectedVendorId: vendorId);
  }

  void setSort(SearchSort sort) {
    state = state.copyWith(sort: sort);
  }

  void toggleViewMode() {
    state = state.copyWith(
      viewMode:
          state.viewMode == SearchViewMode.grid ? SearchViewMode.list : SearchViewMode.grid,
    );
  }

  void toggleInStock() {
    state = state.copyWith(onlyInStock: !state.onlyInStock);
  }

  void toggleQuickDelivery() {
    state = state.copyWith(quickDeliveryOnly: !state.quickDeliveryOnly);
  }

  void clearFilters() {
    state = state.copyWith(
      selectedCategoryId: null,
      selectedVendorId: null,
      sort: SearchSort.relevance,
      onlyInStock: false,
      quickDeliveryOnly: false,
      clearCategory: true,
      clearVendor: true,
    );
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

final trendingSearchesProvider = Provider<List<String>>((ref) {
  return mockTrendingSearches;
});

final searchSuggestionsProvider = FutureProvider<List<String>>((ref) async {
  final query = ref.watch(searchProvider).query.trim().toLowerCase();
  if (query.isEmpty) {
    final recents = ref.watch(searchProvider).recentSearches;
    return [...recents, ...mockTrendingSearches].toSet().take(6).toList();
  }

  final products = await ref.watch(productsProvider.future);
  final vendors = await ref.watch(nearbyVendorsProvider.future);

  final productMatches = products
      .where((product) => product.name.toLowerCase().contains(query))
      .map((product) => product.name);
  final vendorMatches = vendors
      .where((vendor) => vendor.name.toLowerCase().contains(query))
      .map((vendor) => vendor.name);
  final categoryMatches = mockCategories
      .where((category) => category.label.toLowerCase().contains(query))
      .map((category) => category.label);

  return [...productMatches, ...vendorMatches, ...categoryMatches]
      .toSet()
      .take(8)
      .toList(growable: false);
});

final searchResultsProvider = FutureProvider<List<Product>>((ref) async {
  final state = ref.watch(searchProvider);
  final products = await ref.watch(productsProvider.future);
  final vendors = await ref.watch(nearbyVendorsProvider.future);
  final query = state.query.trim().toLowerCase();

  var results = products.where((product) {
    final vendor = vendors.firstWhere(
      (item) => item.id == product.vendorId,
      orElse: () => vendors.first, // Fallback if vendor not found
    );
    final searchableText = [
      product.name,
      product.description,
      product.tags.join(' '),
      vendor.name,
      vendor.area,
    ].join(' ').toLowerCase();

    final matchesQuery = query.isEmpty || searchableText.contains(query);
    final matchesCategory =
        state.selectedCategoryId == null || product.categoryId == state.selectedCategoryId;
    final matchesVendor =
        state.selectedVendorId == null || product.vendorId == state.selectedVendorId;
    final matchesStock = !state.onlyInStock || product.isInStock;
    final matchesDelivery = !state.quickDeliveryOnly || product.etaMinutes <= 20;

    return matchesQuery &&
        matchesCategory &&
        matchesVendor &&
        matchesStock &&
        matchesDelivery;
  }).toList();

  switch (state.sort) {
    case SearchSort.priceLow:
      results.sort((left, right) => left.effectivePrice.compareTo(right.effectivePrice));
      break;
    case SearchSort.priceHigh:
      results.sort((left, right) => right.effectivePrice.compareTo(left.effectivePrice));
      break;
    case SearchSort.rating:
      results.sort((left, right) => right.rating.compareTo(left.rating));
      break;
    case SearchSort.distance:
      results.sort((left, right) => left.distanceKm.compareTo(right.distanceKm));
      break;
    case SearchSort.relevance:
      results.sort((left, right) {
        final trendScoreLeft = left.isTrending ? 1 : 0;
        final trendScoreRight = right.isTrending ? 1 : 0;
        return trendScoreRight.compareTo(trendScoreLeft);
      });
      break;
  }

  return results;
});
