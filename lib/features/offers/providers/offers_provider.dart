import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../data/repositories/offer_repository.dart';
import '../../../shared/models/commerce_offer.dart';

final offerRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return OfferRepository(apiClient);
});

final activeOffersProvider = FutureProvider<List<CommerceOffer>>((ref) async {
  final repository = ref.watch(offerRepositoryProvider);
  return await repository.getActiveOffers();
});

final featuredOffersProvider = FutureProvider<List<CommerceOffer>>((ref) async {
  final offers = await ref.watch(activeOffersProvider.future);
  final sorted = [...offers];
  sorted.sort((left, right) => left.endsAt.compareTo(right.endsAt));
  return sorted;
});
