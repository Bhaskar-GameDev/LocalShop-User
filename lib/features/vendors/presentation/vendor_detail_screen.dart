import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/widgets/commerce_visual.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/rating_badge.dart';

class VendorDetailScreen extends ConsumerWidget {
  const VendorDetailScreen({
    super.key,
    required this.vendorId,
  });

  final String vendorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(vendorByIdProvider(vendorId));
    final wishlist = ref.watch(wishlistProvider);
    final profile = ref.watch(profileProvider);

    return vendorAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'Oops!',
          subtitle: err.toString(),
        ),
      ),
      data: (vendor) {
        if (vendor == null) {
          return const Scaffold(
            body: EmptyStateWidget(
              icon: Icons.storefront_outlined,
              title: 'Store unavailable',
              subtitle: 'This merchant is not in our current catalog.',
            ),
          );
        }

        final productsAsync = ref.watch(productsByVendorProvider(vendor.id));

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Cinematic Vendor Header
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                stretch: true,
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
                          profile.favoriteVendorIds.contains(vendor.id)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: profile.favoriteVendorIds.contains(vendor.id) ? AppColors.danger : AppColors.primaryText,
                        ),
                        onPressed: () => ref.read(profileProvider.notifier).toggleFavoriteVendor(vendor.id),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CommerceVisual(
                        visualKey: vendor.bannerKey,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                              Colors.black.withOpacity(0.6),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Store Info Card
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -30),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vendor.name,
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      vendor.tagline ?? 'Fresh products delivered to your door',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              RatingBadge(rating: vendor.rating),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Divider(height: 1),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StoreMeta(icon: Icons.timer_outlined, label: '${vendor.deliveryTimeMinutes}m'),
                              _StoreMeta(icon: Icons.location_on_outlined, label: AppFormatters.distance(vendor.distanceKm)),
                              _StoreMeta(icon: Icons.shopping_bag_outlined, label: 'Free Delivery'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Merchant Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    children: [
                      _ActionButton(icon: Icons.call_rounded, label: 'Call Store', onTap: () {}),
                      const SizedBox(width: 12),
                      _ActionButton(icon: Icons.chat_bubble_rounded, label: 'Chat', onTap: () {}),
                      const SizedBox(width: 12),
                      _ActionButton(icon: Icons.directions_rounded, label: 'Navigate', onTap: () {}),
                    ],
                  ),
                ),
              ),

              // Product Grid Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 32, AppSpacing.lg, 16),
                  child: Row(
                    children: [
                      const Text(
                        'Our Products',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.5),
                      ),
                      const Spacer(),
                      const Icon(Icons.tune_rounded, size: 20, color: AppColors.secondaryText),
                    ],
                  ),
                ),
              ),

              // Products Grid
              productsAsync.when(
                loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
                error: (err, _) => SliverToBoxAdapter(child: Center(child: Text('Error: $err'))),
                data: (products) => SliverPadding(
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
                          vendor: vendor,
                          onTap: () => context.push('${AppRoutes.product}/${product.id}'),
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
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        );
      },
    );
  }
}

class _StoreMeta extends StatelessWidget {
  const _StoreMeta({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.brand),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.primaryText),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.brand),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
