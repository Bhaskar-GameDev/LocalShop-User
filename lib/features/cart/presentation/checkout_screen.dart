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
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../features/orders/providers/orders_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../shared/components/section_panel.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/primary_button.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  late final TextEditingController _couponController;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final summary = ref.watch(cartSummaryProvider);
    final profile = ref.watch(profileProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final selectedPayment = ref.watch(selectedPaymentMethodProvider);
    final lines = ref.watch(cartLinesProvider);

    if (lines.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Padding(
          padding: AppSpacing.pagePadding,
          child: EmptyStateWidget(
            icon: Icons.shopping_bag_outlined,
            title: 'Nothing to check out yet',
            subtitle: 'Add a few nearby products first to place a mock order.',
            actionLabel: 'Go to search',
            onAction: () => context.go(AppRoutes.search),
          ),
        ),
      );
    }

    final etaMin = lines
        .map((line) => line.product.etaMinutes)
        .reduce((current, next) => current < next ? current : next);
    final storeCount = lines.map((line) => line.product.vendorId).toSet().length;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            SectionPanel(
              color: AppColors.brandSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery snapshot',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '$storeCount stores - delivery starting in about $etaMin mins',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Select address', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final address in profile.addresses) ...[
              _SelectableTile(
                title: address.label,
                subtitle: '${address.line1}, ${address.landmark}',
                selected: selectedAddress?.id == address.id,
                onTap: () {
                  ref.read(profileProvider.notifier).selectAddress(address.id);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            Text('Payment method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final payment in profile.paymentMethods) ...[
              _SelectableTile(
                title: payment.label,
                subtitle: payment.subtitle,
                selected: selectedPayment?.id == payment.id,
                onTap: () {
                  ref.read(profileProvider.notifier).selectPayment(payment.id);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            SectionPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Coupon', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          decoration: const InputDecoration(
                            hintText: 'Enter promo code',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.tonal(
                        onPressed: () {
                          final value = _couponController.text.trim().toUpperCase();
                          if (value == AppConstants.couponCode) {
                            ref.read(cartProvider.notifier).applyCoupon(value);
                            SnackbarService.showSuccess(context, 'Coupon applied');
                          } else {
                            SnackbarService.showSuccess(
                              context,
                              'Try ${AppConstants.couponCode} for this mock flow',
                            );
                          }
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                  if (cartState.couponCode != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Chip(label: Text('Applied: ${cartState.couponCode}')),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order summary',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final line in summary.lines) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${line.product.name} x${line.quantity}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          AppFormatters.currency(line.payableTotal),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const Divider(height: AppSpacing.xl),
                  _CheckoutSummaryRow(
                    label: 'Offer savings',
                    value: '-${AppFormatters.currency(summary.offerSavings)}',
                  ),
                  _CheckoutSummaryRow(
                    label: 'Coupon savings',
                    value: '-${AppFormatters.currency(summary.couponSavings)}',
                  ),
                  _CheckoutSummaryRow(
                    label: 'Delivery fee',
                    value: summary.deliveryFee == 0
                        ? 'FREE'
                        : AppFormatters.currency(summary.deliveryFee),
                  ),
                  const Divider(height: AppSpacing.xl),
                  _CheckoutSummaryRow(
                    label: 'To pay',
                    value: AppFormatters.currency(summary.total),
                    emphasize: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Place mock order',
              icon: Icons.check_circle_rounded,
              onPressed: () {
                final createdOrders = ref.read(ordersProvider.notifier).placeOrders(
                      lines: summary.lines,
                      addressLabel: selectedAddress?.label ?? 'Home',
                      paymentLabel: selectedPayment == null
                          ? 'Cash on delivery'
                          : '${selectedPayment.label} ${selectedPayment.subtitle}',
                      couponCode: cartState.couponCode,
                    );
                ref.read(cartProvider.notifier).clearCart();
                for (final order in createdOrders) {
                  ref.read(notificationsProvider.notifier).addOrderUpdate(
                        'Order ${order.id} placed',
                        'Your ${order.addressLabel} delivery is being prepared.',
                      );
                }
                SnackbarService.showSuccess(
                  context,
                  createdOrders.length > 1
                      ? '${createdOrders.length} mock orders placed'
                      : 'Mock order placed',
                );
                context.push(
                  '${AppRoutes.orderTracking}/${createdOrders.first.id}',
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? AppColors.brand : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.brand : AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutSummaryRow extends StatelessWidget {
  const _CheckoutSummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
