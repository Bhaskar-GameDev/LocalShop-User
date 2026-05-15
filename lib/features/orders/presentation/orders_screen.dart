import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/mock_delay_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/orders/providers/orders_provider.dart';
import '../../../features/products/providers/product_providers.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../shared/components/section_panel.dart';
import '../../../shared/models/order_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/order_timeline_card.dart';
import '../../../shared/widgets/primary_button.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final activeOrders = ref.watch(activeOrdersProvider);
    final vendorsAsync = ref.watch(nearbyVendorsProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.brand,
          child: vendorsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (vendors) => productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (products) => _loading
                  ? const Center(child: CircularProgressIndicator())
                  : orders.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: AppSpacing.pagePadding,
                          children: [
                            EmptyStateWidget(
                              icon: Icons.receipt_long_rounded,
                              title: 'No orders yet',
                              subtitle: 'Place a mock order to unlock tracking, notifications, and timelines.',
                              actionLabel: 'Start shopping',
                              onAction: () => context.go(AppRoutes.home),
                            ),
                          ],
                        )
                      : ListView(
                          padding: AppSpacing.pagePadding,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: SectionPanel(
                                    color: AppColors.brandSoft,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Active', style: Theme.of(context).textTheme.bodySmall),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text('${activeOrders.length}', style: Theme.of(context).textTheme.headlineMedium),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: SectionPanel(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Delivered', style: Theme.of(context).textTheme.bodySmall),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text('${orders.where((order) => order.status == OrderStatus.delivered).length}', style: Theme.of(context).textTheme.headlineMedium),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text('Live orders', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.md),
                            for (final order in activeOrders) ...[
                              _OrderCard(
                                order: order,
                                vendorName: vendors.firstWhere((v) => v.id == order.vendorId, orElse: () => vendors.first).name,
                                itemCount: order.items.fold<int>(0, (sum, item) => sum + item.quantity),
                                leadProduct: products.firstWhere((p) => p.id == order.items.first.productId, orElse: () => products.first).name,
                                onTrack: () => context.push('${AppRoutes.orderTracking}/${order.id}'),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            const SizedBox(height: AppSpacing.xl),
                            Text('Recent history', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.md),
                            for (final order in orders.where((order) => order.status == OrderStatus.delivered)) ...[
                              _OrderCard(
                                order: order,
                                vendorName: vendors.firstWhere((v) => v.id == order.vendorId, orElse: () => vendors.first).name,
                                itemCount: order.items.fold<int>(0, (sum, item) => sum + item.quantity),
                                leadProduct: products.firstWhere((p) => p.id == order.items.first.productId, orElse: () => products.first).name,
                                onTrack: () => context.push('${AppRoutes.orderTracking}/${order.id}'),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            const SizedBox(height: AppSpacing.xxxl + 72),
                          ],
                        ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.vendorName,
    required this.itemCount,
    required this.leadProduct,
    required this.onTrack,
  });

  final OrderModel order;
  final String vendorName;
  final int itemCount;
  final String leadProduct;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.id, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$vendorName - $itemCount items',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      leadProduct,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chip(label: Text(AppFormatters.orderStatus(order.status))),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (order.status != OrderStatus.delivered)
            OrderTimelineCard(status: order.status, showConnector: false),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Placed ${AppFormatters.placedAt(order.placedAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              PrimaryButton(
                label: order.status == OrderStatus.delivered
                    ? 'View'
                    : 'Track order',
                icon: Icons.local_shipping_rounded,
                onPressed: onTrack,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
