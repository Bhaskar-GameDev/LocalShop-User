import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/wishlist_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(wishlistProductsProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: SafeArea(
        child: productsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (products) => vendorsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (vendors) => products.isEmpty
                ? Padding(
                    padding: AppSpacing.pagePadding,
                    child: EmptyStateWidget(
                      icon: Icons.favorite_border_rounded,
                      title: 'Your wishlist is empty',
                      subtitle: 'Save products you want to revisit, compare, or buy later.',
                      actionLabel: 'Explore products',
                      onAction: () => context.go(AppRoutes.search),
                    ),
                  )
                : ListView.separated(
                    padding: AppSpacing.pagePadding,
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final vendor = vendors.firstWhere(
                        (item) => item.id == product.vendorId,
                        orElse: () => vendors.first,
                      );
                      return WishlistCard(
                        product: product,
                        vendor: vendor,
                        onRemove: () => ref.read(wishlistProvider.notifier).remove(product.id),
                        onAddToCart: () {
                          ref.read(cartProvider.notifier).addProduct(product.id);
                          SnackbarService.showSuccess(context, '${product.name} added to cart');
                        },
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
