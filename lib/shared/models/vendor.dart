import 'review.dart';

class Vendor {
  const Vendor({
    required this.id,
    required this.name,
    required this.tagline,
    required this.area,
    required this.deliveryTimeMinutes,
    required this.rating,
    required this.distanceKm,
    required this.deliveryRadiusKm,
    required this.isOpen,
    required this.bannerKey,
    required this.logoKey,
    required this.categoryIds,
    required this.reviewCount,
    required this.reviews,
    this.description,
  });

  final String id;
  final String name;
  final String tagline;
  final String? description;
  final String area;
  final int deliveryTimeMinutes;
  final double rating;
  final double distanceKm;
  final double deliveryRadiusKm;
  final bool isOpen;
  final String bannerKey;
  final String logoKey;
  final List<String> categoryIds;
  final int reviewCount;
  final List<Review> reviews;
  
  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] as String,
      name: (json['name'] ?? json['shop_name']) as String,
      tagline: (json['tagline'] ?? '') as String,
      description: json['description'] as String?,
      area: (json['area'] ?? json['address'] ?? '') as String,
      deliveryTimeMinutes: (json['deliveryTimeMinutes'] ?? 30) as int,
      rating: (json['rating'] ?? 4.5 as num).toDouble(),
      distanceKm: (json['distanceKm'] ?? 0.0 as num).toDouble(),
      deliveryRadiusKm: (json['deliveryRadiusKm'] ?? 5.0 as num).toDouble(),
      isOpen: (json['isOpen'] ?? true) as bool,
      bannerKey: (json['bannerKey'] ?? json['shop_image_url'] ?? 'default_banner') as String,
      logoKey: (json['logoKey'] ?? json['shop_image_url'] ?? 'default_logo') as String,
      categoryIds: json['categoryIds'] != null 
          ? List<String>.from(json['categoryIds'] as List<dynamic>)
          : [],
      reviewCount: (json['reviewCount'] ?? 0) as int,
      reviews: json['reviews'] != null
          ? (json['reviews'] as List<dynamic>)
              .map((item) => Review.fromJson(item as Map<String, dynamic>))
              .toList(growable: false)
          : [],
    );
  }
}
