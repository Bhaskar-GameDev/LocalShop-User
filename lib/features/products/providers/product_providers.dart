import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../data/repositories/product_repository.dart';
import '../../../shared/models/product.dart';

final productRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductRepository(apiClient);
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProducts();
});

final productByIdProvider = FutureProvider.family<Product?, String>((ref, id) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProductById(id);
});

final trendingProductsProvider = FutureProvider<List<Product>>((ref) async {
  // Logic could be different on backend, for now fetch all and filter or use specific endpoint if exists
  final products = await ref.watch(productsProvider.future);
  return products.where((p) => p.isTrending).toList();
});

final productsByVendorProvider = FutureProvider.family<List<Product>, String>((ref, vendorId) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getProducts(shopId: vendorId);
});

final nearbyProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return await repository.getNearbyProducts(lat: 12.9716, lng: 77.5946);
});

class ProductCatalogState {
  const ProductCatalogState({
    required this.recentlyViewedIds,
  });

  final List<String> recentlyViewedIds;

  ProductCatalogState copyWith({
    List<String>? recentlyViewedIds,
  }) {
    return ProductCatalogState(
      recentlyViewedIds: recentlyViewedIds ?? this.recentlyViewedIds,
    );
  }
}

class ProductCatalogNotifier extends Notifier<ProductCatalogState> {
  @override
  ProductCatalogState build() {
    return const ProductCatalogState(
      recentlyViewedIds: [],
    );
  }

  void markViewed(String productId) {
    final ids = [...state.recentlyViewedIds]
      ..remove(productId)
      ..insert(0, productId);
    state = state.copyWith(
      recentlyViewedIds: ids.take(8).toList(growable: false),
    );
  }

  void clearRecentlyViewed() {
    state = state.copyWith(recentlyViewedIds: const []);
  }
}

final productCatalogProvider =
    NotifierProvider<ProductCatalogNotifier, ProductCatalogState>(
  ProductCatalogNotifier.new,
);
