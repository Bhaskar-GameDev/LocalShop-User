import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/mock/mock_seed_data.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/models/cart_item.dart';
import '../../../shared/models/order_model.dart';
import '../../cart/providers/cart_provider.dart';

class OrdersNotifier extends Notifier<List<OrderModel>> {
  @override
  List<OrderModel> build() {
    return mockOrders;
  }

  void advanceStatus(String orderId) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          order.copyWith(status: _nextStatus(order.status))
        else
          order,
    ];
  }

  List<OrderModel> placeOrders({
    required List<CartLine> lines,
    required String addressLabel,
    required String paymentLabel,
    required String? couponCode,
  }) {
    final grouped = <String, List<CartLine>>{};
    for (final line in lines) {
      grouped.putIfAbsent(line.product.vendorId, () => <CartLine>[]).add(line);
    }

    var couponApplied = false;
    final createdOrders = <OrderModel>[];
    for (final entry in grouped.entries) {
      final vendorLines = entry.value;
      final subtotal =
          vendorLines.fold<double>(0, (sum, line) => sum + line.payableTotal);
      final offerSavings =
          vendorLines.fold<double>(0, (sum, line) => sum + line.savings);
      final couponSavings = !couponApplied &&
              couponCode == AppConstants.couponCode &&
              subtotal > 0
          ? AppConstants.couponDiscount
          : 0.0;
      couponApplied = couponSavings > 0;
      final deliveryFee = subtotal >= AppConstants.freeDeliveryThreshold
          ? 0.0
          : AppConstants.defaultDeliveryFee;

      final order = OrderModel(
        id: 'LS-${2049 + state.length + createdOrders.length}',
        vendorId: entry.key,
        items: vendorLines
            .map(
              (line) => CartItem(
                productId: line.product.id,
                quantity: line.quantity,
              ),
            )
            .toList(growable: false),
        subtotal: subtotal,
        savings: offerSavings + couponSavings,
        deliveryFee: deliveryFee,
        status: OrderStatus.orderPlaced,
        placedAt: DateTime.now(),
        etaMinutes: vendorLines
            .map((line) => line.product.etaMinutes)
            .fold<int>(0, (best, eta) => best == 0 ? eta : best < eta ? best : eta),
        addressLabel: addressLabel,
        paymentLabel: paymentLabel,
      );
      createdOrders.add(order);
    }

    state = [...createdOrders, ...state];
    return createdOrders;
  }

  OrderStatus _nextStatus(OrderStatus current) {
    switch (current) {
      case OrderStatus.orderPlaced:
        return OrderStatus.accepted;
      case OrderStatus.accepted:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.outForDelivery;
      case OrderStatus.outForDelivery:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
        return OrderStatus.delivered;
    }
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<OrderModel>>(
  OrdersNotifier.new,
);

final activeOrdersProvider = Provider<List<OrderModel>>((ref) {
  return ref
      .watch(ordersProvider)
      .where((order) => order.status != OrderStatus.delivered)
      .toList(growable: false);
});

final orderByIdProvider = Provider.family<OrderModel?, String>((ref, orderId) {
  return ref.watch(ordersProvider).firstWhereOrNull((order) => order.id == orderId);
});
