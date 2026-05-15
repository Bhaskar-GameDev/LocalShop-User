class Product {
  const Product({
    required this.id,
    required this.name,
    required this.unit,
    required this.description,
    required this.categoryId,
    required this.vendorId,
    required this.price,
    required this.offerPrice,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.distanceKm,
    required this.etaMinutes,
    required this.imageKey,
    required this.galleryKeys,
    required this.badges,
    required this.highlights,
    required this.isTrending,
    required this.isRecommended,
    required this.isFlashSale,
    required this.isNewArrival,
    required this.tags,
  });

  final String id;
  final String name;
  final String unit;
  final String description;
  final String categoryId;
  final String vendorId;
  final double price;
  final double? offerPrice;
  final double rating;
  final int reviewCount;
  final int stock;
  final double distanceKm;
  final int etaMinutes;
  final String imageKey;
  final List<String> galleryKeys;
  final List<String> badges;
  final List<String> highlights;
  final bool isTrending;
  final bool isRecommended;
  final bool isFlashSale;
  final bool isNewArrival;
  final List<String> tags;

  bool get isInStock => stock > 0;

  double get effectivePrice => offerPrice ?? price;

  int get discountPercent {
    if (offerPrice == null || offerPrice == 0 || offerPrice! >= price) {
      return 0;
    }
    return (((price - offerPrice!) / price) * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: (json['name'] ?? json['product_name']) as String,
      unit: (json['unit'] ?? 'pcs') as String,
      description: (json['description'] ?? '') as String,
      categoryId: (json['categoryId'] ?? '') as String,
      vendorId: (json['vendorId'] ?? json['shopId'] ?? '') as String,
      price: (json['price'] ?? json['actual_price'] ?? 0.0 as num).toDouble(),
      offerPrice: (json['offerPrice'] ?? json['offer_price'] as num?)?.toDouble(),
      rating: (json['rating'] ?? 4.0 as num).toDouble(),
      reviewCount: (json['reviewCount'] ?? 0) as int,
      stock: (json['stock'] ?? json['stock_quantity'] ?? 0) as int,
      distanceKm: (json['distanceKm'] ?? 0.0 as num).toDouble(),
      etaMinutes: (json['etaMinutes'] ?? 30) as int,
      imageKey: (json['imageKey'] ?? json['imageUrl'] ?? 'default_product') as String,
      galleryKeys: json['galleryKeys'] != null 
          ? List<String>.from(json['galleryKeys'] as List<dynamic>)
          : [],
      badges: json['badges'] != null 
          ? List<String>.from(json['badges'] as List<dynamic>)
          : [],
      highlights: json['highlights'] != null 
          ? List<String>.from(json['highlights'] as List<dynamic>)
          : [],
      isTrending: (json['isTrending'] ?? false) as bool,
      isRecommended: (json['isRecommended'] ?? false) as bool,
      isFlashSale: (json['isFlashSale'] ?? false) as bool,
      isNewArrival: (json['isNewArrival'] ?? false) as bool,
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'] as List<dynamic>)
          : [],
    );
  }
}
