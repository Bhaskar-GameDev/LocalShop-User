import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/mock/mock_seed_data.dart';
import '../../../core/services/mock_delay_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/offers/providers/offers_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../shared/models/product.dart';
import '../../../shared/models/vendor.dart';
import '../../../shared/widgets/offer_banner.dart';
import '../../../shared/widgets/product_card.dart';

class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  Future<void> _hydrate() async {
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

  Vendor _vendorFor(String vendorId, List<Vendor> vendors) {
    return vendors.firstWhere((vendor) => vendor.id == vendorId);
  }

  List<Product> _productsFromOffers(List<String> ids, List<Product> products) {
    return products.where((product) => ids.contains(product.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final offersAsync = ref.watch(featuredOffersProvider);
    final productsAsync = ref.watch(productsProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);
    final wishlist = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.brand,
          displacement: 40,
          child: offersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (offers) => productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (products) => vendorsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (vendors) => CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Special Deals',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 32, letterSpacing: -1.2),
                                ),
                                _CartButton(onTap: () => context.push(AppRoutes.cart)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Exclusive local offers updated every hour.',
                              style: TextStyle(color: AppColors.secondaryText.withOpacity(0.8), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Featured Offer Carousel
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 200,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          itemCount: offers.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final offer = offers[index];
                            return SizedBox(
                              width: MediaQuery.of(context).size.width * 0.85,
                              child: OfferBanner(
                                offer: offer,
                                countdownText: AppFormatters.countdown(offer.endsAt, DateTime.now()),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Dynamic Offer Rails
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 32),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final offer = offers[index];
                            final offerProducts = _productsFromOffers(offer.productIds, products);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: AppColors.brand,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              offer.title,
                                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                                            ),
                                            Text(
                                              offer.description,
                                              style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 320,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                                    itemCount: offerProducts.length,
                                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                                    itemBuilder: (context, index) {
                                      final product = offerProducts[index];
                                      return SizedBox(
                                        width: 180,
                                        child: ProductCard(
                                          product: product,
                                          vendor: _vendorFor(product.vendorId, vendors),
                                          onTap: () => context.push('${AppRoutes.product}/${product.id}'),
                                          onAdd: () => ref.read(cartProvider.notifier).addProduct(product.id),
                                          onDecrease: () {},
                                          onWishlist: () {},
                                          inWishlist: wishlist.contains(product.id),
                                          quantity: ref.watch(productQuantityInCartProvider(product.id)),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 40),
                              ],
                            );
                          },
                          childCount: offers.length,
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primaryText),
      ),
    );
  }
}
