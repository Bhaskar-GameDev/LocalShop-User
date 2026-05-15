class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.line1,
    required this.landmark,
    required this.isPrimary,
  });

  final String id;
  final String label;
  final String line1;
  final String landmark;
  final bool isPrimary;

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      id: json['id'] as String,
      label: json['label'] as String,
      line1: json['line1'] as String,
      landmark: json['landmark'] as String,
      isPrimary: json['isPrimary'] as bool,
    );
  }
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String subtitle;
  final bool isDefault;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      label: json['label'] as String,
      subtitle: json['subtitle'] as String,
      isDefault: json['isDefault'] as bool,
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.city,
    required this.loyaltyTier,
    required this.rewardPoints,
    required this.addresses,
    required this.paymentMethods,
    required this.favoriteVendorIds,
    required this.notificationPreferences,
    required this.selectedAddressId,
    required this.selectedPaymentId,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String city;
  final String loyaltyTier;
  final int rewardPoints;
  final List<DeliveryAddress> addresses;
  final List<PaymentMethod> paymentMethods;
  final List<String> favoriteVendorIds;
  final Map<String, bool> notificationPreferences;
  final String selectedAddressId;
  final String selectedPaymentId;

  UserProfile copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? city,
    String? loyaltyTier,
    int? rewardPoints,
    List<DeliveryAddress>? addresses,
    List<PaymentMethod>? paymentMethods,
    List<String>? favoriteVendorIds,
    Map<String, bool>? notificationPreferences,
    String? selectedAddressId,
    String? selectedPaymentId,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      loyaltyTier: loyaltyTier ?? this.loyaltyTier,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      addresses: addresses ?? this.addresses,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      favoriteVendorIds: favoriteVendorIds ?? this.favoriteVendorIds,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      selectedPaymentId: selectedPaymentId ?? this.selectedPaymentId,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      city: json['city'] as String,
      loyaltyTier: json['loyaltyTier'] as String,
      rewardPoints: json['rewardPoints'] as int,
      addresses: (json['addresses'] as List<dynamic>)
          .map((item) => DeliveryAddress.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      paymentMethods: (json['paymentMethods'] as List<dynamic>)
          .map((item) => PaymentMethod.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      favoriteVendorIds:
          List<String>.from(json['favoriteVendorIds'] as List<dynamic>),
      notificationPreferences: Map<String, bool>.from(
        json['notificationPreferences'] as Map<String, dynamic>,
      ),
      selectedAddressId: json['selectedAddressId'] as String,
      selectedPaymentId: json['selectedPaymentId'] as String,
    );
  }
}
