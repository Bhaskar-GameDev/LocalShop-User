import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/models/product.dart';
import '../../products/providers/product_providers.dart';

class CartState {
  const CartState({
    required this.quantities,
    required this.couponCode,
  });

  final Map<String, int> quantities;
  final String? couponCode;

  CartState copyWith({
    Map<String, int>? quantities,
    String? couponCode,
    bool clearCoupon = false,
  }) {
    return CartState(
      quantities: quantities ?? this.quantities,
      couponCode: clearCoupon ? null : couponCode ?? this.couponCode,
    );
  }
}

class CartLine {
  const CartLine({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get mrpTotal => product.price * quantity;

  double get payableTotal => product.effectivePrice * quantity;

  double get savings => (product.price - product.effectivePrice) * quantity;
}

class CartSummary {
  const CartSummary({
    required this.lines,
    required this.itemCount,
    required this.mrpTotal,
    required this.subtotal,
    required this.offerSavings,
    required this.couponSavings,
    required this.deliveryFee,
    required this.total,
  });

  final List<CartLine> lines;
  final int itemCount;
  final double mrpTotal;
  final double subtotal;
  final double offerSavings;
  final double couponSavings;
  final double deliveryFee;
  final double total;
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() {
    return const CartState(
      quantities: {'product_4': 1},
      couponCode: null,
    );
  }

  void addProduct(String productId) {
    final updated = {...state.quantities};
    updated.update(productId, (value) => value + 1, ifAbsent: () => 1);
    state = state.copyWith(quantities: updated);
  }

  void increase(String productId) => addProduct(productId);

  void decrease(String productId) {
    final updated = {...state.quantities};
    final current = updated[productId];
    if (current == null) {
      return;
    }
    if (current <= 1) {
      updated.remove(productId);
    } else {
      updated[productId] = current - 1;
    }
    state = state.copyWith(quantities: updated);
  }

  void remove(String productId) {
    final updated = {...state.quantities}..remove(productId);
    state = state.copyWith(quantities: updated);
  }

  void applyCoupon(String value) {
    final normalized = value.trim().toUpperCase();
    if (normalized == AppConstants.couponCode) {
      state = state.copyWith(couponCode: normalized);
    }
  }

  void clearCoupon() {
    state = state.copyWith(clearCoupon: true);
  }

  void clearCart() {
    state = const CartState(quantities: {}, couponCode: null);
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

final cartLinesProvider = Provider<List<CartLine>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final quantities = ref.watch(cartProvider).quantities;

  return productsAsync.when(
    data: (products) => products
        .where((product) => quantities.containsKey(product.id))
        .map(
          (product) => CartLine(
            product: product,
            quantity: quantities[product.id] ?? 0,
          ),
        )
        .toList(growable: false),
    loading: () => [],
    error: (_, __) => [],
  );
});

final cartSummaryProvider = Provider<CartSummary>((ref) {
  final lines = ref.watch(cartLinesProvider);
  final couponCode = ref.watch(cartProvider).couponCode;
  final mrpTotal = lines.fold<double>(0, (sum, line) => sum + line.mrpTotal);
  final subtotal = lines.fold<double>(0, (sum, line) => sum + line.payableTotal);
  final offerSavings = lines.fold<double>(0, (sum, line) => sum + line.savings);
  final vendorSubtotals = <String, double>{};
  for (final line in lines) {
    vendorSubtotals.update(
      line.product.vendorId,
      (value) => value + line.payableTotal,
      ifAbsent: () => line.payableTotal,
    );
  }
  final couponSavings = couponCode == AppConstants.couponCode && subtotal > 0
      ? AppConstants.couponDiscount
      : 0.0;
  final deliveryFee = lines.isEmpty
      ? 0.0
      : vendorSubtotals.values.fold<double>(
          0,
          (sum, vendorSubtotal) => sum +
              (vendorSubtotal >= AppConstants.freeDeliveryThreshold
                  ? 0.0
                  : AppConstants.defaultDeliveryFee),
        );
  final total = (subtotal - couponSavings + deliveryFee).clamp(0, double.infinity);
  final itemCount = lines.fold<int>(0, (sum, line) => sum + line.quantity);

  return CartSummary(
    lines: lines,
    itemCount: itemCount,
    mrpTotal: mrpTotal,
    subtotal: subtotal,
    offerSavings: offerSavings,
    couponSavings: couponSavings,
    deliveryFee: deliveryFee,
    total: total.toDouble(),
  );
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartSummaryProvider).itemCount;
});

final productQuantityInCartProvider = Provider.family<int, String>((ref, productId) {
  return ref.watch(cartProvider).quantities[productId] ?? 0;
});
