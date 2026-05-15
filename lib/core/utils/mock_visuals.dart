import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class MockVisual {
  const MockVisual({
    required this.icon,
    required this.gradient,
    required this.foreground,
  });

  final IconData icon;
  final List<Color> gradient;
  final Color foreground;
}

abstract final class MockVisuals {
  static MockVisual of(String key) {
    return _map[key] ?? _fallback;
  }

  static const _fallback = MockVisual(
    icon: Icons.storefront_rounded,
    gradient: [AppColors.brand, AppColors.brandDark],
    foreground: AppColors.surface,
  );

  static const Map<String, MockVisual> _map = {
    'fresh_crate': MockVisual(
      icon: Icons.local_grocery_store_rounded,
      gradient: [AppColors.brand, AppColors.mint],
      foreground: AppColors.surface,
    ),
    'fruit_bowl': MockVisual(
      icon: Icons.eco_rounded,
      gradient: [AppColors.coral, AppColors.amber],
      foreground: AppColors.surface,
    ),
    'dairy_drop': MockVisual(
      icon: Icons.opacity_rounded,
      gradient: [AppColors.sky, AppColors.navy],
      foreground: AppColors.surface,
    ),
    'snack_pack': MockVisual(
      icon: Icons.cookie_rounded,
      gradient: [AppColors.amber, AppColors.coral],
      foreground: AppColors.ink,
    ),
    'pharma_fast': MockVisual(
      icon: Icons.medication_rounded,
      gradient: [AppColors.navy, AppColors.brand],
      foreground: AppColors.surface,
    ),
    'home_care': MockVisual(
      icon: Icons.cleaning_services_rounded,
      gradient: [AppColors.sky, AppColors.mint],
      foreground: AppColors.ink,
    ),
    'bakery_box': MockVisual(
      icon: Icons.bakery_dining_rounded,
      gradient: [AppColors.peach, AppColors.coral],
      foreground: AppColors.ink,
    ),
    'tea_time': MockVisual(
      icon: Icons.emoji_food_beverage_rounded,
      gradient: [AppColors.brandDark, AppColors.leaf],
      foreground: AppColors.surface,
    ),
    'pet_corner': MockVisual(
      icon: Icons.pets_rounded,
      gradient: [AppColors.lime, AppColors.mint],
      foreground: AppColors.ink,
    ),
    'tech_drop': MockVisual(
      icon: Icons.headphones_rounded,
      gradient: [AppColors.navy, AppColors.sky],
      foreground: AppColors.surface,
    ),
    'flower_lane': MockVisual(
      icon: Icons.local_florist_rounded,
      gradient: [AppColors.peach, AppColors.amber],
      foreground: AppColors.ink,
    ),
    'quick_juice': MockVisual(
      icon: Icons.local_drink_rounded,
      gradient: [AppColors.lime, AppColors.brand],
      foreground: AppColors.ink,
    ),
    'ice_treat': MockVisual(
      icon: Icons.icecream_rounded,
      gradient: [AppColors.sky, AppColors.peach],
      foreground: AppColors.ink,
    ),
    'rice_bag': MockVisual(
      icon: Icons.shopping_basket_rounded,
      gradient: [AppColors.brandSoft, AppColors.mint],
      foreground: AppColors.ink,
    ),
    'city_fresh': MockVisual(
      icon: Icons.store_rounded,
      gradient: [AppColors.brandDark, AppColors.brand],
      foreground: AppColors.surface,
    ),
    'night_mart': MockVisual(
      icon: Icons.access_time_filled_rounded,
      gradient: [AppColors.navy, AppColors.brandDark],
      foreground: AppColors.surface,
    ),
    'daily_basket': MockVisual(
      icon: Icons.shopping_bag_rounded,
      gradient: [AppColors.brand, AppColors.lime],
      foreground: AppColors.ink,
    ),
    'wellness_hub': MockVisual(
      icon: Icons.favorite_rounded,
      gradient: [AppColors.coral, AppColors.brand],
      foreground: AppColors.surface,
    ),
    'artisan_corner': MockVisual(
      icon: Icons.local_cafe_rounded,
      gradient: [AppColors.peach, AppColors.amber],
      foreground: AppColors.ink,
    ),
    'home_plus': MockVisual(
      icon: Icons.home_rounded,
      gradient: [AppColors.mint, AppColors.sky],
      foreground: AppColors.ink,
    ),
    'flash_sale': MockVisual(
      icon: Icons.bolt_rounded,
      gradient: [AppColors.coral, AppColors.amber],
      foreground: AppColors.surface,
    ),
    'green_week': MockVisual(
      icon: Icons.local_offer_rounded,
      gradient: [AppColors.brand, AppColors.brandDark],
      foreground: AppColors.surface,
    ),
    'free_delivery': MockVisual(
      icon: Icons.delivery_dining_rounded,
      gradient: [AppColors.sky, AppColors.brand],
      foreground: AppColors.surface,
    ),
  };
}
