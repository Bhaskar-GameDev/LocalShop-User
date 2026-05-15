class CommerceOffer {
  const CommerceOffer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.discountLabel,
    required this.visualKey,
    required this.categoryId,
    required this.vendorId,
    required this.productIds,
    required this.endsAt,
    required this.highlightNote,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String discountLabel;
  final String visualKey;
  final String? categoryId;
  final String? vendorId;
  final List<String> productIds;
  final DateTime endsAt;
  final String highlightNote;

  factory CommerceOffer.fromJson(Map<String, dynamic> json) {
    return CommerceOffer(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: (json['subtitle'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      discountLabel: (json['discountLabel'] ?? '${json['discountPercentage']}% OFF') as String,
      visualKey: (json['visualKey'] ?? 'default_offer') as String,
      categoryId: json['categoryId'] as String?,
      vendorId: json['vendorId'] as String?,
      productIds: json['productId'] != null 
          ? [json['productId'] as String]
          : List<String>.from(json['productIds'] ?? []),
      endsAt: DateTime.parse((json['endsAt'] ?? json['end_time'] ?? DateTime.now().toIso8601String()) as String),
      highlightNote: (json['highlightNote'] ?? '') as String,
    );
  }
}
