import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/mock/mock_seed_data.dart';
import '../../../core/services/mock_delay_service.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/home/providers/home_provider.dart';
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../features/offers/providers/offers_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/search/providers/search_provider.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/models/product.dart';
import '../../../shared/models/vendor.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/vendor_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  var _loading = true;
  double _headerOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    _warmup();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final opacity = (1.0 - (_scrollController.offset / 100)).clamp(0.0, 1.0);
    if (opacity != _headerOpacity) {
      setState(() => _headerOpacity = opacity);
    }
  }

  Future<void> _warmup() async {
    await MockDelayService.brief();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await MockDelayService.medium();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openProduct(Product product) {
    ref.read(productCatalogProvider.notifier).markViewed(product.id);
    context.push('${AppRoutes.product}/${product.id}');
  }

  void _addToCart(Product product) {
    ref.read(cartProvider.notifier).addProduct(product.id);
    SnackbarService.showSuccess(context, '${product.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    final address = ref.watch(selectedAddressProvider);
    final trendingAsync = ref.watch(trendingProductsProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);
    final unread = ref.watch(unreadNotificationCountProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(trendingProductsProvider);
              ref.invalidate(nearbyVendorsProvider);
              await Future.wait([
                ref.read(trendingProductsProvider.future),
                ref.read(nearbyVendorsProvider.future),
              ]);
            },
            displacement: 120,
            color: AppColors.brand,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top Space for Sticky Header
                const SliverToBoxAdapter(child: SizedBox(height: 160)),

                // Hero Banner Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: _PremiumHeroBanner(
                      onTap: () => context.go(AppRoutes.offers),
                    ),
                  ),
                ),

                // Category Chips (Horizontal Scroll)
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(
                          title: 'Shop by Category',
                          actionLabel: 'View all',
                          onAction: () {},
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          child: Row(
                            children: mockCategories.map((cat) => Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _CategoryPill(
                                label: cat.label,
                                icon: _getCategoryIcon(cat.id),
                                color: _getCategoryColor(cat.id),
                                onTap: () {
                                  ref.read(searchProvider.notifier).selectCategory(cat.id);
                                  context.go(AppRoutes.search);
                                },
                              ),
                            )).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Trending Product Rail
                SliverToBoxAdapter(
                  child: trendingAsync.when(
                    data: (products) => _ProductRail(
                      title: 'Trending Near You',
                      products: products,
                      vendors: vendorsAsync.value ?? [],
                      wishlist: wishlist,
                      onTap: _openProduct,
                      onAdd: _addToCart,
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                  ),
                ),

                // Nearby Vendors Section
                SliverToBoxAdapter(
                  child: vendorsAsync.when(
                    data: (vendors) => Container(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(
                            title: 'Trusted Local Shops',
                            actionLabel: 'Explore',
                            onAction: () => context.go(AppRoutes.shops),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            itemCount: (vendors.length > 3) ? 3 : vendors.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 16),
                            itemBuilder: (context, index) => VendorCard(
                              vendor: vendors[index],
                              onTap: () => context.push('${AppRoutes.vendor}/${vendors[index].id}'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),

          // Sticky Floating Premium Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _FloatingHeader(
              opacity: _headerOpacity,
              address: address?.label ?? 'Koramangala, Bengaluru',
              notificationCount: unread,
              onSearchTap: () => context.go(AppRoutes.search),
              onNotificationTap: () => context.push(AppRoutes.notifications),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String id) {
    switch (id) {
      case 'cat_grocery': return Icons.shopping_basket_rounded;
      case 'cat_pharmacy': return Icons.medication_rounded;
      case 'cat_bakery': return Icons.bakery_dining_rounded;
      default: return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String id) {
    switch (id) {
      case 'cat_grocery': return const Color(0xFFF0FDF4);
      case 'cat_pharmacy': return const Color(0xFFFEF2F2);
      case 'cat_bakery': return const Color(0xFFFFF7ED);
      default: return AppColors.mutedSurface;
    }
  }
}

class _FloatingHeader extends StatelessWidget {
  const _FloatingHeader({
    required this.opacity,
    required this.address,
    required this.notificationCount,
    required this.onSearchTap,
    required this.onNotificationTap,
  });

  final double opacity;
  final String address;
  final int notificationCount;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, MediaQuery.of(context).padding.top + 10, AppSpacing.lg, 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9 * opacity),
            border: Border(
              bottom: BorderSide(
                color: AppColors.border.withOpacity(0.2 * opacity),
              ),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: AppColors.brand, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'YOUR LOCATION',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                                color: AppColors.secondaryText.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              address,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _HeaderAction(
                    icon: Icons.notifications_none_rounded,
                    count: notificationCount,
                    onTap: onNotificationTap,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onSearchTap,
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.mutedSurface.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.brand, size: 22),
                      const SizedBox(width: 12),
                      Text(
                        'Search for products, shops...',
                        style: TextStyle(
                          color: AppColors.secondaryText.withOpacity(0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.tune_rounded, color: AppColors.secondaryText, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumHeroBanner extends StatelessWidget {
  const _PremiumHeroBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          gradient: AppColors.emeraldMint,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.brand.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                Icons.local_shipping_rounded,
                size: 200,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: const Text(
                      'FREE DELIVERY',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Get everything in\n15 minutes.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.border.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.brand, size: 34),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRail extends ConsumerWidget {
  const _ProductRail({
    required this.title,
    required this.products,
    required this.vendors,
    required this.wishlist,
    required this.onTap,
    required this.onAdd,
  });

  final String title;
  final List<Product> products;
  final List<Vendor> vendors;
  final Set<String> wishlist;
  final ValueChanged<Product> onTap;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: title,
          actionLabel: 'View all',
          onAction: () {},
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 340,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final product = products[index];
              final vendor = vendors.firstWhere(
                (v) => v.id == product.vendorId,
                orElse: () => vendors.first, // Fallback to first if not found
              );
              return SizedBox(
                width: 180,
                child: ProductCard(
                  product: product,
                  vendor: vendor,
                  onTap: () => onTap(product),
                  onAdd: () => onAdd(product),
                  onDecrease: () {},
                  onWishlist: () {},
                  inWishlist: wishlist.contains(product.id),
                  quantity: ref.watch(productQuantityInCartProvider(product.id)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.count, required this.onTap});
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.mutedSurface,
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 24, color: AppColors.primaryText),
            if (count > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
