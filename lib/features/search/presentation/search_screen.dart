import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/mock/mock_seed_data.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/responsive.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/search/providers/search_provider.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/models/product.dart';
import '../../../shared/models/vendor.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/product_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncController(String query) {
    if (_controller.text == query) return;
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
  }

  Vendor _vendorFor(String vendorId, List<Vendor> vendors) {
    return vendors.firstWhere((vendor) => vendor.id == vendorId);
  }

  void _openProduct(Product product) {
    ref.read(productCatalogProvider.notifier).markViewed(product.id);
    context.push('${AppRoutes.product}/${product.id}');
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    _syncController(searchState.query);
    final productsAsync = ref.watch(searchResultsProvider);
    final suggestionsAsync = ref.watch(searchSuggestionsProvider);
    final trendingSearches = ref.watch(trendingSearchesProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Premium Search Header
            _SearchHeader(
              controller: _controller,
              query: searchState.query,
              onChanged: ref.read(searchProvider.notifier).setQuery,
              onClear: () => ref.read(searchProvider.notifier).setQuery(''),
              onBack: () => context.pop(),
            ),

            // Main Content
            Expanded(
              child: productsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (products) {
                  final vendors = vendorsAsync.value ?? [];
                  return CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Filter Section
                      SliverToBoxAdapter(
                        child: _FilterBar(
                          searchState: searchState,
                          vendors: vendors,
                          onToggleInStock: ref.read(searchProvider.notifier).toggleInStock,
                          onToggleQuickDelivery: ref.read(searchProvider.notifier).toggleQuickDelivery,
                          onSelectVendor: ref.read(searchProvider.notifier).selectVendor,
                        ),
                      ),

                      // Sorting & View Mode
                      SliverToBoxAdapter(
                        child: _SortAndViewBar(
                          resultCount: products.length,
                          searchState: searchState,
                          onSort: ref.read(searchProvider.notifier).setSort,
                          onToggleView: ref.read(searchProvider.notifier).toggleViewMode,
                        ),
                      ),

                      // Suggestions or Results
                      if (searchState.query.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SuggestionBlock(
                                  title: 'Recent Searches',
                                  items: searchState.recentSearches,
                                  onTap: (val) {
                                    ref.read(searchProvider.notifier).setQuery(val);
                                    ref.read(searchProvider.notifier).commitSearch(val);
                                  },
                                ),
                                const SizedBox(height: 32),
                                _SuggestionBlock(
                                  title: 'Trending Right Now',
                                  items: trendingSearches,
                                  onTap: (val) {
                                    ref.read(searchProvider.notifier).setQuery(val);
                                    ref.read(searchProvider.notifier).commitSearch(val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (products.isEmpty)
                        const SliverFillRemaining(
                          child: EmptyStateWidget(
                            icon: Icons.search_off_rounded,
                            title: 'No results found',
                            subtitle: 'Try adjusting your search or removing some filters.',
                          ),
                        )
                      else if (searchState.viewMode == SearchViewMode.grid)
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          sliver: SliverGrid(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: Responsive.productColumns(context),
                              crossAxisSpacing: AppSpacing.gridGap,
                              mainAxisSpacing: AppSpacing.gridGap,
                              childAspectRatio: 0.52,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = products[index];
                                return ProductCard(
                                  product: product,
                                  vendor: _vendorFor(product.vendorId, vendors),
                                  onTap: () => _openProduct(product),
                                  onAdd: () {
                                    ref.read(cartProvider.notifier).addProduct(product.id);
                                    SnackbarService.showSuccess(context, '${product.name} added to cart');
                                  },
                                  onDecrease: () {},
                                  onWishlist: () {},
                                  inWishlist: wishlist.contains(product.id),
                                  quantity: ref.watch(productQuantityInCartProvider(product.id)),
                                );
                              },
                              childCount: products.length,
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = products[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: ProductCard(
                                    product: product,
                                    vendor: _vendorFor(product.vendorId, vendors),
                                    listMode: true,
                                    onTap: () => _openProduct(product),
                                    onAdd: () => ref.read(cartProvider.notifier).addProduct(product.id),
                                    onDecrease: () {},
                                    onWishlist: () {},
                                    inWishlist: wishlist.contains(product.id),
                                    quantity: ref.watch(productQuantityInCartProvider(product.id)),
                                  ),
                                );
                              },
                              childCount: products.length,
                            ),
                          ),
                        ),

                      const SliverToBoxAdapter(child: SizedBox(height: 120)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border.withOpacity(0.5)),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: const TextStyle(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'Search for groceries, shops...',
                  hintStyle: TextStyle(color: AppColors.secondaryText.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.brand),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: onClear,
                          icon: const Icon(Icons.cancel_rounded, color: AppColors.secondaryText, size: 20),
                        )
                      : const Icon(Icons.mic_none_rounded, color: AppColors.secondaryText),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.searchState,
    required this.vendors,
    required this.onToggleInStock,
    required this.onToggleQuickDelivery,
    required this.onSelectVendor,
  });

  final SearchState searchState;
  final List<Vendor> vendors;
  final VoidCallback onToggleInStock;
  final VoidCallback onToggleQuickDelivery;
  final ValueChanged<String?> onSelectVendor;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          _FilterChip(
            label: 'In Stock',
            isSelected: searchState.onlyInStock,
            onTap: onToggleInStock,
          ),
          const SizedBox(width: 10),
          _FilterChip(
            label: 'Fast Delivery',
            isSelected: searchState.quickDeliveryOnly,
            onTap: onToggleQuickDelivery,
          ),
          const SizedBox(width: 10),
          for (final v in vendors.take(3)) ...[
            _FilterChip(
              label: v.name,
              isSelected: searchState.selectedVendorId == v.id,
              onTap: () => onSelectVendor(searchState.selectedVendorId == v.id ? null : v.id),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.isSelected, required this.onTap});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brand : AppColors.cardSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: isSelected ? AppColors.brand : AppColors.border.withOpacity(0.6),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.primaryText,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SortAndViewBar extends StatelessWidget {
  const _SortAndViewBar({
    required this.resultCount,
    required this.searchState,
    required this.onSort,
    required this.onToggleView,
  });

  final int resultCount;
  final SearchState searchState;
  final ValueChanged<SearchSort> onSort;
  final VoidCallback onToggleView;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$resultCount items nearby',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: -0.5),
          ),
          Row(
            children: [
              _IconButton(
                icon: Icons.swap_vert_rounded,
                onTap: () {}, // Show sort bottom sheet in real app
              ),
              const SizedBox(width: 12),
              _IconButton(
                icon: searchState.viewMode == SearchViewMode.grid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                onTap: onToggleView,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Icon(icon, size: 20, color: AppColors.primaryText),
      ),
    );
  }
}

class _SuggestionBlock extends StatelessWidget {
  const _SuggestionBlock({required this.title, required this.items, required this.onTap});
  final String title;
  final List<String> items;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.secondaryText)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) => GestureDetector(
            onTap: () => onTap(item),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border.withOpacity(0.4)),
              ),
              child: Text(item, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          )).toList(),
        ),
      ],
    );
  }
}
