import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../offers/providers/offers_provider.dart';
import '../../products/providers/product_providers.dart';
import '../../vendors/providers/vendor_provider.dart';

class HomeMetric {
  const HomeMetric({
    required this.title,
    required this.value,
    required this.caption,
  });

  final String title;
  final String value;
  final String caption;
}

final homeMetricsProvider = FutureProvider<List<HomeMetric>>((ref) async {
  final vendors = await ref.watch(nearbyVendorsProvider.future);
  final products = await ref.watch(productsProvider.future);
  final openVendors = vendors.where((vendor) => vendor.isOpen).length;
  final fastProducts = products.where((product) => product.etaMinutes <= 15).length;
  final dealProducts = products.where((product) => product.discountPercent >= 10).length;

  return [
    HomeMetric(
      title: 'Vendors live',
      value: '$openVendors',
      caption: 'Stores delivering around you',
    ),
    HomeMetric(
      title: 'Under 15 mins',
      value: '$fastProducts',
      caption: 'Products from quick partners',
    ),
    HomeMetric(
      title: 'Deals nearby',
      value: '$dealProducts',
      caption: 'Discounted products available now',
    ),
  ];
});

final spotlightOfferProvider = FutureProvider((ref) async {
  final offers = await ref.watch(featuredOffersProvider.future);
  return offers.isEmpty ? null : offers.first;
});
