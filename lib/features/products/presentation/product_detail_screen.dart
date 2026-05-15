import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/models/vendor.dart';
import '../../../shared/widgets/commerce_visual.dart';
import '../../../shared/widgets/empty_state_widget.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(productCatalogProvider.notifier).markViewed(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productByIdProvider(widget.productId));
    final wishlist = ref.watch(wishlistProvider);

    return productAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'Oops!',
          subtitle: err.toString(),
        ),
      ),
      data: (product) {
        if (product == null) {
          return const Scaffold(
            body: EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: 'Product not found',
              subtitle: 'This item is currently unavailable.',
            ),
          );
        }

        final vendorAsync = ref.watch(vendorByIdProvider(product.vendorId));

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Premium Image Header
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.primaryText),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: Icon(
                          wishlist.contains(product.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: wishlist.contains(product.id) ? AppColors.danger : AppColors.primaryText,
                        ),
                        onPressed: () => ref.read(wishlistProvider.notifier).toggle(product.id),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: CommerceVisual(
                    visualKey: product.imageKey,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),

              // Product Details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.brand.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                            ),
                            child: const Text(
                              'IN STOCK',
                              style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w900, fontSize: 10),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${product.rating} (120+ reviews)',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            AppFormatters.currency(product.effectivePrice),
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: AppColors.brand),
                          ),
                          const SizedBox(width: 12),
                          if (product.offerPrice != null)
                            Text(
                              AppFormatters.currency(product.price),
                              style: TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.secondaryText.withOpacity(0.5),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Product Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _StatItem(icon: Icons.delivery_dining_rounded, label: '${product.etaMinutes}m Delivery'),
                          _StatItem(icon: Icons.verified_user_rounded, label: 'Quality Assured'),
                          _StatItem(icon: Icons.cached_rounded, label: '7-Day Return'),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      const Text(
                        'Description',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.description,
                        style: TextStyle(color: AppColors.secondaryText.withOpacity(0.8), height: 1.6, fontWeight: FontWeight.w500),
                      ),
                      
                      const SizedBox(height: 40),
                      const Text(
                        'Sold By',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      vendorAsync.when(
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const Text('Vendor info unavailable'),
                        data: (vendor) => _VendorTile(vendor: vendor),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          bottomNavigationBar: _BottomActionBar(
            price: product.effectivePrice,
            onAdd: () {
              ref.read(cartProvider.notifier).addProduct(product.id);
              SnackbarService.showSuccess(context, '${product.name} added to cart');
            },
            onDecrease: () {
              ref.read(cartProvider.notifier).remove(product.id);
            },
            onWishlist: () {
              ref.read(wishlistProvider.notifier).toggle(product.id);
            },
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.cardSurface, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.brand, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.secondaryText),
        ),
      ],
    );
  }
}

class _VendorTile extends StatelessWidget {
  const _VendorTile({required this.vendor});
  final Vendor? vendor;

  @override
  Widget build(BuildContext context) {
    if (vendor == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => context.push('${AppRoutes.vendor}/${vendor!.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CommerceVisual(visualKey: vendor!.logoKey, width: 56, height: 56),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendor!.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    '${vendor!.deliveryTimeMinutes}m Delivery • ${vendor!.rating} Rating',
                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.secondaryText),
          ],
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.price,
    required this.onAdd,
    required this.onDecrease,
    required this.onWishlist,
  });

  final double price;
  final VoidCallback onAdd;
  final VoidCallback onDecrease;
  final VoidCallback onWishlist;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10)),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOTAL PRICE', style: TextStyle(color: AppColors.secondaryText.withOpacity(0.6), fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1)),
              Text(AppFormatters.currency(price), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.primaryText)),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: AppColors.brand.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'ADD TO BASKET',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
