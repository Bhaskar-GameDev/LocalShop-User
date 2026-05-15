import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../shared/widgets/cart_item_card.dart';
import '../../../shared/widgets/empty_state_widget.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  late final TextEditingController _couponController;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController(text: AppConstants.couponCode);
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = ref.watch(cartLinesProvider);
    final summary = ref.watch(cartSummaryProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Basket', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -0.5)),
        centerTitle: false,
      ),
      body: lines.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.shopping_basket_rounded,
              title: 'Your basket is empty',
              subtitle: 'Add items from local shops to start your order.',
            )
          : vendorsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (vendors) => CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final line = lines[index];
                          final vendor = vendors.firstWhere(
                            (v) => v.id == line.product.vendorId,
                            orElse: () => vendors.first, // Fallback
                          );
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: CartItemCard(
                              line: line,
                              vendor: vendor,
                              onIncrease: () => ref.read(cartProvider.notifier).increase(line.product.id),
                              onDecrease: () => ref.read(cartProvider.notifier).decrease(line.product.id),
                              onRemove: () => ref.read(cartProvider.notifier).remove(line.product.id),
                            ),
                          );
                        },
                        childCount: lines.length,
                      ),
                    ),
                  ),

                // Coupon Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Apply Coupon', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border.withOpacity(0.5)),
                                  ),
                                  child: TextField(
                                    controller: _couponController,
                                    decoration: const InputDecoration(
                                      hintText: 'Enter code',
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  if (_couponController.text.toUpperCase() == AppConstants.couponCode) {
                                    ref.read(cartProvider.notifier).applyCoupon(_couponController.text.toUpperCase());
                                    SnackbarService.showSuccess(context, 'Coupon applied!');
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  decoration: BoxDecoration(color: AppColors.brand, borderRadius: BorderRadius.circular(12)),
                                  child: const Text('APPLY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Order Summary
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Order Summary', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                          const SizedBox(height: 16),
                          _SummaryRow(label: 'Item Total', value: AppFormatters.currency(summary.mrpTotal)),
                          _SummaryRow(label: 'Shop Discount', value: '-${AppFormatters.currency(summary.offerSavings)}', isSavings: true),
                          _SummaryRow(label: 'Delivery Fee', value: summary.deliveryFee == 0 ? 'FREE' : AppFormatters.currency(summary.deliveryFee)),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _SummaryRow(label: 'Total Payable', value: AppFormatters.currency(summary.total), isTotal: true),
                        ],
                      ),
                    ),
                  ),
                ),

                ],
              ),
            ),
      bottomNavigationBar: _CheckoutBar(
        total: summary.total,
        onProceed: () => context.push(AppRoutes.checkout),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.isSavings = false, this.isTotal = false});
  final String label;
  final String value;
  final bool isSavings;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600, fontSize: isTotal ? 16 : 14, color: AppColors.secondaryText)),
          Text(value, style: TextStyle(fontWeight: isTotal ? FontWeight.w900 : FontWeight.w800, fontSize: isTotal ? 18 : 14, color: isSavings ? AppColors.success : AppColors.primaryText)),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.total, required this.onProceed});
  final double total;
  final VoidCallback onProceed;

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
              const Text('PAYABLE', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1)),
              Text(AppFormatters.currency(total), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: GestureDetector(
              onTap: onProceed,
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
                  child: Text('PROCEED TO PAY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
