import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/product.dart';
import '../../products/providers/product_providers.dart';

class WishlistNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    return <String>{'product_5', 'product_12'};
  }

  void toggle(String productId) {
    final updated = {...state};
    if (!updated.add(productId)) {
      updated.remove(productId);
    }
    state = updated;
  }

  void remove(String productId) {
    final updated = {...state}..remove(productId);
    state = updated;
  }
}

final wishlistProvider = NotifierProvider<WishlistNotifier, Set<String>>(
  WishlistNotifier.new,
);

final wishlistProductsProvider = FutureProvider<List<Product>>((ref) async {
  final ids = ref.watch(wishlistProvider);
  final products = await ref.watch(productsProvider.future);
  return products
      .where((product) => ids.contains(product.id))
      .toList(growable: false);
});
