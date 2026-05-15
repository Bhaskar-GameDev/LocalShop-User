import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/snackbar_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/notifications/providers/notifications_provider.dart';
import '../../../features/orders/providers/orders_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../shared/components/section_panel.dart';
import '../../../shared/models/order_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/order_timeline_card.dart';
import '../../../shared/widgets/primary_button.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Track order')),
        body: Padding(
          padding: AppSpacing.pagePadding,
          child: const EmptyStateWidget(
            icon: Icons.location_off_rounded,
            title: 'Order not found',
            subtitle: 'This mock order could not be located.',
          ),
        ),
      );
    }

    final vendorAsync = ref.watch(vendorByIdProvider(order.vendorId));
    final productsAsync = ref.watch(productsProvider);
    const statuses = [
      OrderStatus.orderPlaced,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    final progress = (statuses.indexOf(order.status) + 1) / statuses.length;

    return Scaffold(
      appBar: AppBar(title: Text('Track ${order.id}')),
      body: SafeArea(
        child: vendorAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (vendor) => productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (products) => ListView(
              padding: AppSpacing.pagePadding,
              children: [
                SectionPanel(
                  color: AppColors.brandSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor?.name ?? 'Vendor', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(vendor?.tagline ?? 'Fresh delivery in progress', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.md),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        backgroundColor: AppColors.border,
                        color: AppColors.brand,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.status == OrderStatus.delivered ? 'Delivered' : 'ETA ${order.etaMinutes} mins',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Chip(label: Text(AppFormatters.orderStatus(order.status))),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                OrderTimelineCard(status: order.status),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Contact vendor',
                        icon: Icons.phone_in_talk_rounded,
                        isSecondary: true,
                        onPressed: () {
                          SnackbarService.showSuccess(context, 'Vendor contact is mocked in this prototype');
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Advance status',
                        icon: Icons.play_arrow_rounded,
                        onPressed: order.status == OrderStatus.delivered
                            ? null
                            : () {
                                final nextStatus = switch (order.status) {
                                  OrderStatus.orderPlaced => OrderStatus.accepted,
                                  OrderStatus.accepted => OrderStatus.preparing,
                                  OrderStatus.preparing => OrderStatus.outForDelivery,
                                  OrderStatus.outForDelivery => OrderStatus.delivered,
                                  OrderStatus.delivered => OrderStatus.delivered,
                                };
                                ref.read(ordersProvider.notifier).advanceStatus(order.id);
                                ref.read(notificationsProvider.notifier).addOrderUpdate(
                                      'Order ${order.id} updated',
                                      'Status changed to ${AppFormatters.orderStatus(nextStatus)}',
                                    );
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Items in this order', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.md),
                      for (final item in order.items) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                products.firstWhere((p) => p.id == item.productId, orElse: () => products.first).name,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text('x${item.quantity}', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const Divider(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(child: Text('Delivery address', style: Theme.of(context).textTheme.bodyMedium)),
                          Text(order.addressLabel, style: Theme.of(context).textTheme.titleSmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
