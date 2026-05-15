import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../data/repositories/vendor_repository.dart';
import '../../../shared/models/vendor.dart';

final vendorRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return VendorRepository(apiClient);
});

final nearbyVendorsProvider = FutureProvider<List<Vendor>>((ref) async {
  final repository = ref.watch(vendorRepositoryProvider);
  // Defaulting to a fixed location for now, should use a location service
  return await repository.getNearbyShops(lat: 12.9716, lng: 77.5946);
});

final vendorByIdProvider = FutureProvider.family<Vendor?, String>((ref, id) async {
  final repository = ref.watch(vendorRepositoryProvider);
  return await repository.getShopById(id);
});
