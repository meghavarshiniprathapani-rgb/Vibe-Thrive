import 'package:flutter/material.dart';

enum DietaryTag {
  highProtein('High Protein'),
  veg('Pure Veg'),
  vegan('Vegan'),
  lowCarb('Low Carb'),
  glutenFree('Gluten-Free'),
  balanced('Balanced'),
  chefSpecial('Chef Special');

  const DietaryTag(this.label);
  final String label;
}

/// Exact 8 Vibe&Thrive food ordering categories.
enum MenuCategory {
  healthyBowls(
    'Healthy Bowls',
    'Macro-balanced grain & protein bowls',
    Icons.ramen_dining_rounded,
    'assets/images/hero_bowl.jpg',
  ),
  soupsAndSalads(
    'Soups & Salads',
    'Warm broths & crisp seasonal greens',
    Icons.eco_rounded,
    'assets/images/soups_salads.jpg',
  ),
  mainCourse(
    'Main Course',
    'Homestyle curries, dals & grill plates',
    Icons.restaurant_rounded,
    'assets/images/homestyle_thali.jpg',
  ),
  breads(
    'Breads',
    'Multigrain rotis, phulkas & garlic naans',
    Icons.bakery_dining_rounded,
    'assets/images/breads.jpg',
  ),
  rice(
    'Rice',
    'Fragrant pulaos, biryanis & millet bowls',
    Icons.rice_bowl_rounded,
    'assets/images/rice_dishes.jpg',
  ),
  snacksAndChaats(
    'Snacks & Chaats',
    'Guilt-free bites & elevated street chaats',
    Icons.tapas_rounded,
    'assets/images/snacks_chaats.jpg',
  ),
  desserts(
    'Desserts',
    'Wholesome sweets & refined-sugar-free treats',
    Icons.icecream_rounded,
    'assets/images/desserts.jpg',
  ),
  drinks(
    'Drinks',
    'Cold-blended smoothies & wellness coolers',
    Icons.local_cafe_rounded,
    'assets/images/berry_smoothie.jpg',
  );

  const MenuCategory(
    this.label,
    this.subtitle,
    this.icon,
    this.imageAsset,
  );

  final String label;
  final String subtitle;
  final IconData icon;
  final String imageAsset;
}

class NutritionInfo {
  const NutritionInfo({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.fiberGrams,
  });

  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final int fiberGrams;
}

class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.label,
    this.priceDelta = 0,
    this.proteinDelta = 0,
    this.calorieDelta = 0,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final double priceDelta;
  final int proteinDelta;
  final int calorieDelta;
  final bool isDefault;
}

class CustomizationGroup {
  const CustomizationGroup({
    required this.id,
    required this.title,
    required this.options,
    this.isRequired = true,
    this.maxSelections = 1,
  });

  final String id;
  final String title;
  final List<CustomizationOption> options;
  final bool isRequired;
  final int maxSelections;
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.description,
    required this.price,
    required this.imageAsset,
    required this.category,
    required this.isVeg,
    required this.rating,
    required this.ratingCount,
    required this.prepTimeMinutes,
    required this.nutrition,
    required this.tags,
    required this.allergens,
    this.isPopular = false,
    this.isSubscriptionEligible = true,
    this.originalPrice,
    this.customizationGroups = const [],
  });

  final String id;
  final String name;
  final String shortDescription;
  final String description;
  final double price;
  final double? originalPrice;
  final String imageAsset;
  final MenuCategory category;
  final bool isVeg;
  final double rating;
  final int ratingCount;
  final int prepTimeMinutes;
  final NutritionInfo nutrition;
  final List<DietaryTag> tags;
  final List<String> allergens;
  final bool isPopular;
  final bool isSubscriptionEligible;
  final List<CustomizationGroup> customizationGroups;

  bool get isVegan => tags.contains(DietaryTag.vegan);
}

class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageAsset,
    this.couponCode,
    this.isSubscriptionBanner = false,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imageAsset;
  final String? couponCode;
  final bool isSubscriptionBanner;
}
