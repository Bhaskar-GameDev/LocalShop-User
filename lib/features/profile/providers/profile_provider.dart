import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock/mock_seed_data.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/models/profile.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return mockUserProfile;
  }

  void selectAddress(String addressId) {
    state = state.copyWith(selectedAddressId: addressId);
  }

  void selectPayment(String paymentId) {
    state = state.copyWith(selectedPaymentId: paymentId);
  }

  void togglePreference(String key) {
    final updated = Map<String, bool>.from(state.notificationPreferences);
    updated[key] = !(updated[key] ?? false);
    state = state.copyWith(notificationPreferences: updated);
  }

  void toggleFavoriteVendor(String vendorId) {
    final favorites = [...state.favoriteVendorIds];
    if (favorites.contains(vendorId)) {
      favorites.remove(vendorId);
    } else {
      favorites.add(vendorId);
    }
    state = state.copyWith(favoriteVendorIds: favorites);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

final selectedAddressProvider = Provider<DeliveryAddress?>((ref) {
  final profile = ref.watch(profileProvider);
  return profile.addresses.firstWhereOrNull(
    (address) => address.id == profile.selectedAddressId,
  );
});

final selectedPaymentMethodProvider = Provider<PaymentMethod?>((ref) {
  final profile = ref.watch(profileProvider);
  return profile.paymentMethods.firstWhereOrNull(
    (method) => method.id == profile.selectedPaymentId,
  );
});
