import '../../domain/models/cart_item.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/subscription.dart';
import '../../domain/models/user.dart';
import '../repositories/kitchen_repository.dart';

/// Clearly labelled MOCK repository for frontend prototyping.
/// Replace via `kitchenRepositoryProvider` override when live backend is ready.
class MockKitchenRepository implements KitchenRepository {
  const MockKitchenRepository();

  static const _baseGrainGroup = CustomizationGroup(
    id: 'base',
    title: 'Choose Your Base',
    isRequired: true,
    maxSelections: 1,
    options: [
      CustomizationOption(
        id: 'quinoa',
        label: 'Tri-Color Quinoa & Herb Mix',
        isDefault: true,
      ),
      CustomizationOption(
        id: 'brown_rice',
        label: 'Jeera Brown Rice',
        calorieDelta: 25,
      ),
      CustomizationOption(
        id: 'millet',
        label: 'Organic Foxtail Millet',
        priceDelta: 20,
        proteinDelta: 2,
        calorieDelta: -15,
      ),
      CustomizationOption(
        id: 'greens',
        label: 'Warm Greens & Cabbage Base',
        calorieDelta: -90,
      ),
    ],
  );

  static const _proteinBoostGroup = CustomizationGroup(
    id: 'boost',
    title: 'Extra Boosters',
    isRequired: false,
    maxSelections: 2,
    options: [
      CustomizationOption(
        id: 'extra_paneer',
        label: 'Extra Tandoori Paneer (60g)',
        priceDelta: 75,
        proteinDelta: 12,
        calorieDelta: 145,
      ),
      CustomizationOption(
        id: 'avocado',
        label: 'Fresh Sliced Avocado',
        priceDelta: 85,
        proteinDelta: 2,
        calorieDelta: 110,
      ),
      CustomizationOption(
        id: 'chickpeas',
        label: 'Roasted Masala Chickpeas',
        priceDelta: 40,
        proteinDelta: 6,
        calorieDelta: 95,
      ),
    ],
  );

  static const _spiceGroup = CustomizationGroup(
    id: 'spice',
    title: 'Spice Preference',
    isRequired: true,
    maxSelections: 1,
    options: [
      CustomizationOption(id: 'mild', label: 'Mild & Soothing'),
      CustomizationOption(id: 'medium', label: 'Balanced Medium', isDefault: true),
      CustomizationOption(id: 'fiery', label: 'Extra Fiery'),
    ],
  );

  @override
  List<MenuItem> getMenuItems() {
    return const [
      // 1. Healthy Bowls
      MenuItem(
        id: 'vt-bowl-01',
        name: 'Tandoori Paneer Quinoa Bowl',
        shortDescription: 'Charred paneer, tri-color quinoa, avocado & mint chutney',
        description:
            'Overnight-marinated cottage cheese paired with fluffy tri-color quinoa, garlic broccoli, pickled red onions, avocado slices, toasted pumpkin seeds, and house mint-coriander drizzle.',
        price: 349,
        originalPrice: 389,
        imageAsset: 'assets/images/hero_bowl.jpg',
        category: MenuCategory.healthyBowls,
        isVeg: true,
        isPopular: true,
        rating: 4.9,
        ratingCount: 642,
        prepTimeMinutes: 20,
        nutrition: NutritionInfo(
          calories: 560,
          proteinGrams: 28,
          carbsGrams: 48,
          fatGrams: 24,
          fiberGrams: 9,
        ),
        tags: [DietaryTag.veg, DietaryTag.highProtein, DietaryTag.glutenFree, DietaryTag.chefSpecial],
        allergens: ['Dairy', 'Seeds'],
        customizationGroups: [_baseGrainGroup, _proteinBoostGroup, _spiceGroup],
      ),
      MenuItem(
        id: 'vt-bowl-02',
        name: 'Smoked Makhani Chicken Bowl',
        shortDescription: 'Grilled chicken tikka, light cashew makhani & brown rice',
        description:
            'Flame-kissed chicken tikka simmered in a slow-roasted tomato-cashew reduction, over fragrant jeera brown rice with charred peppers, cucumber-mint kachumber, and toasted almonds.',
        price: 379,
        imageAsset: 'assets/images/butter_chicken_bowl.jpg',
        category: MenuCategory.healthyBowls,
        isVeg: false,
        isPopular: true,
        rating: 4.8,
        ratingCount: 518,
        prepTimeMinutes: 22,
        nutrition: NutritionInfo(
          calories: 615,
          proteinGrams: 42,
          carbsGrams: 54,
          fatGrams: 22,
          fiberGrams: 7,
        ),
        tags: [DietaryTag.highProtein, DietaryTag.chefSpecial, DietaryTag.balanced],
        allergens: ['Dairy', 'Tree Nuts'],
        customizationGroups: [_baseGrainGroup, _proteinBoostGroup, _spiceGroup],
      ),
      MenuItem(
        id: 'vt-bowl-03',
        name: 'Sesame Teriyaki Tofu Bowl',
        shortDescription: 'Crispy glazed tofu, edamame, sesame broccoli & brown rice',
        description:
            'Plant-powered energy bowl with crisp organic tofu glazed in house ginger-tamari teriyaki, edamame, garlic-sesame broccoli, purple cabbage, and light sriracha drizzle.',
        price: 339,
        imageAsset: 'assets/images/teriyaki_tofu_bowl.jpg',
        category: MenuCategory.healthyBowls,
        isVeg: true,
        rating: 4.8,
        ratingCount: 274,
        prepTimeMinutes: 20,
        nutrition: NutritionInfo(
          calories: 475,
          proteinGrams: 26,
          carbsGrams: 49,
          fatGrams: 17,
          fiberGrams: 10,
        ),
        tags: [DietaryTag.vegan, DietaryTag.veg, DietaryTag.highProtein, DietaryTag.lowCarb],
        allergens: ['Soy', 'Sesame'],
        customizationGroups: [_baseGrainGroup, _spiceGroup],
      ),

      // 2. Soups & Salads
      MenuItem(
        id: 'vt-soup-01',
        name: 'Roasted Tomato Basil Soup & Salad',
        shortDescription: 'Slow-roasted tomato broth with chickpea avocado salad',
        description:
            'Comforting charred tomato-basil soup made with zero cream, paired with a crisp Mediterranean chickpea, cucumber, cherry tomato, and avocado greens bowl.',
        price: 259,
        imageAsset: 'assets/images/soups_salads.jpg',
        category: MenuCategory.soupsAndSalads,
        isVeg: true,
        isPopular: true,
        rating: 4.7,
        ratingCount: 214,
        prepTimeMinutes: 14,
        nutrition: NutritionInfo(
          calories: 320,
          proteinGrams: 12,
          carbsGrams: 34,
          fatGrams: 14,
          fiberGrams: 9,
        ),
        tags: [DietaryTag.vegan, DietaryTag.veg, DietaryTag.lowCarb, DietaryTag.glutenFree],
        allergens: ['None'],
      ),
      MenuItem(
        id: 'vt-soup-02',
        name: 'Paneer Tikka Crunch Salad',
        shortDescription: 'Warm spiced paneer, foxtail millet, slaw & herb yogurt',
        description:
            'Hearty warm-meets-cold salad tossed with red cabbage slaw, crispy roasted chickpeas, cherry tomatoes, cucumber ribbons, spiced paneer tikka, and mint-herb yogurt.',
        price: 289,
        imageAsset: 'assets/images/paneer_tikka_bowl.jpg',
        category: MenuCategory.soupsAndSalads,
        isVeg: true,
        rating: 4.8,
        ratingCount: 182,
        prepTimeMinutes: 15,
        nutrition: NutritionInfo(
          calories: 410,
          proteinGrams: 24,
          carbsGrams: 32,
          fatGrams: 19,
          fiberGrams: 10,
        ),
        tags: [DietaryTag.veg, DietaryTag.highProtein, DietaryTag.lowCarb, DietaryTag.glutenFree],
        allergens: ['Dairy'],
      ),

      // 3. Main Course
      MenuItem(
        id: 'vt-main-01',
        name: 'Homestyle Nourish Thali',
        shortDescription: 'Dal tadka, palak paneer, 2 phulkas, jeera rice & raita',
        description:
            'Slow-simmered roasted-garlic yellow dal tadka paired with spinach palak paneer, two soft multigrain phulkas, fragrant jeera rice, cucumber-mint raita, and lemon kachumber.',
        price: 299,
        imageAsset: 'assets/images/homestyle_thali.jpg',
        category: MenuCategory.mainCourse,
        isVeg: true,
        isPopular: true,
        rating: 4.9,
        ratingCount: 785,
        prepTimeMinutes: 20,
        nutrition: NutritionInfo(
          calories: 590,
          proteinGrams: 24,
          carbsGrams: 72,
          fatGrams: 21,
          fiberGrams: 12,
        ),
        tags: [DietaryTag.veg, DietaryTag.balanced, DietaryTag.chefSpecial],
        allergens: ['Gluten', 'Dairy'],
        customizationGroups: [_spiceGroup],
      ),
      MenuItem(
        id: 'vt-main-02',
        name: 'High-Protein Grill Thali',
        shortDescription: 'Makhani chicken, dal tadka, 2 phulkas, brown rice & raita',
        description:
            'Portion-controlled grilled makhani chicken alongside protein-rich yellow dal, two multigrain phulkas, steamed jeera brown rice, and cooling mint raita.',
        price: 359,
        imageAsset: 'assets/images/butter_chicken_bowl.jpg',
        category: MenuCategory.mainCourse,
        isVeg: false,
        rating: 4.8,
        ratingCount: 304,
        prepTimeMinutes: 22,
        nutrition: NutritionInfo(
          calories: 640,
          proteinGrams: 44,
          carbsGrams: 62,
          fatGrams: 20,
          fiberGrams: 10,
        ),
        tags: [DietaryTag.highProtein, DietaryTag.balanced],
        allergens: ['Gluten', 'Dairy', 'Tree Nuts'],
        customizationGroups: [_spiceGroup],
      ),

      // 4. Breads
      MenuItem(
        id: 'vt-bread-01',
        name: 'Garlic Herb Multigrain Naan',
        shortDescription: 'Tandoor-baked whole-wheat & millet naan with herb butter',
        description:
            'Soft, blistered multigrain naan brushed lightly with roasted garlic and coriander herb butter. Baked fresh without refined maida.',
        price: 79,
        imageAsset: 'assets/images/breads.jpg',
        category: MenuCategory.breads,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.8,
        ratingCount: 312,
        prepTimeMinutes: 10,
        nutrition: NutritionInfo(
          calories: 210,
          proteinGrams: 7,
          carbsGrams: 34,
          fatGrams: 5,
          fiberGrams: 4,
        ),
        tags: [DietaryTag.veg, DietaryTag.balanced],
        allergens: ['Gluten', 'Dairy'],
      ),
      MenuItem(
        id: 'vt-bread-02',
        name: 'Whole-Wheat Tandoori Roti (Set of 2)',
        shortDescription: 'Crisp-edged atta rotis straight from the clay oven',
        description:
            'Two freshly slapped whole-wheat rotis cooked in the tandoor — perfect sidekick to curries, dals, and dry sabzis.',
        price: 65,
        imageAsset: 'assets/images/breads.jpg',
        category: MenuCategory.breads,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.7,
        ratingCount: 418,
        prepTimeMinutes: 10,
        nutrition: NutritionInfo(
          calories: 220,
          proteinGrams: 8,
          carbsGrams: 42,
          fatGrams: 2,
          fiberGrams: 6,
        ),
        tags: [DietaryTag.veg, DietaryTag.vegan, DietaryTag.balanced],
        allergens: ['Gluten'],
      ),

      // 5. Rice
      MenuItem(
        id: 'vt-rice-01',
        name: 'Subz Paneer Dum Pulao',
        shortDescription: 'Aromatic basmati pulao with spiced paneer & mint raita',
        description:
            'Long-grain aged basmati layered with caramelized onions, saffron, seasonal veggies, charred paneer cubes, and toasted cashews. Served with cool cucumber raita.',
        price: 279,
        imageAsset: 'assets/images/rice_dishes.jpg',
        category: MenuCategory.rice,
        isVeg: true,
        isPopular: true,
        rating: 4.8,
        ratingCount: 295,
        prepTimeMinutes: 18,
        nutrition: NutritionInfo(
          calories: 520,
          proteinGrams: 19,
          carbsGrams: 68,
          fatGrams: 18,
          fiberGrams: 6,
        ),
        tags: [DietaryTag.veg, DietaryTag.glutenFree, DietaryTag.balanced],
        allergens: ['Dairy', 'Tree Nuts'],
        customizationGroups: [_spiceGroup],
      ),
      MenuItem(
        id: 'vt-rice-02',
        name: 'Paneer Tikka Millet Khichdi',
        shortDescription: 'Wholesome foxtail millet & moong dal comfort bowl',
        description:
            'Slow-simmered foxtail millet and yellow moong dal tempered with cumin, ginger, and cow ghee, topped with roasted paneer and crunchy papad crumble.',
        price: 269,
        imageAsset: 'assets/images/paneer_tikka_bowl.jpg',
        category: MenuCategory.rice,
        isVeg: true,
        rating: 4.7,
        ratingCount: 164,
        prepTimeMinutes: 18,
        nutrition: NutritionInfo(
          calories: 460,
          proteinGrams: 21,
          carbsGrams: 58,
          fatGrams: 15,
          fiberGrams: 9,
        ),
        tags: [DietaryTag.veg, DietaryTag.glutenFree, DietaryTag.balanced],
        allergens: ['Dairy'],
      ),

      // 6. Snacks & Chaats
      MenuItem(
        id: 'vt-snack-01',
        name: 'Baked Sprouts & Pomegranate Chaat',
        shortDescription: 'Crispy baked crunch, moong sprouts, curd & chutneys',
        description:
            'Street-style tangy flavour without deep frying. Steamed moong sprouts, baked wheat crisps, sweet tamarind glaze, green mint chutney, whipped curd, pomegranate, and roasted peanuts.',
        price: 169,
        imageAsset: 'assets/images/snacks_chaats.jpg',
        category: MenuCategory.snacksAndChaats,
        isVeg: true,
        isPopular: true,
        isSubscriptionEligible: false,
        rating: 4.9,
        ratingCount: 340,
        prepTimeMinutes: 12,
        nutrition: NutritionInfo(
          calories: 280,
          proteinGrams: 11,
          carbsGrams: 38,
          fatGrams: 9,
          fiberGrams: 7,
        ),
        tags: [DietaryTag.veg, DietaryTag.balanced],
        allergens: ['Dairy', 'Peanuts', 'Gluten'],
      ),
      MenuItem(
        id: 'vt-snack-02',
        name: 'Peri-Peri Chicken & Hummus Wrap',
        shortDescription: 'Whole-wheat wrap, charred chicken, creamy hummus & feta',
        description:
            'Pressed warm to order. Flame-grilled peri-peri chicken strips folded into a soft whole-wheat tortilla with roasted peppers, crisp lettuce, whipped hummus, and feta.',
        price: 299,
        imageAsset: 'assets/images/peri_peri_wrap.jpg',
        category: MenuCategory.snacksAndChaats,
        isVeg: false,
        isSubscriptionEligible: false,
        rating: 4.8,
        ratingCount: 412,
        prepTimeMinutes: 16,
        nutrition: NutritionInfo(
          calories: 490,
          proteinGrams: 34,
          carbsGrams: 44,
          fatGrams: 18,
          fiberGrams: 7,
        ),
        tags: [DietaryTag.highProtein, DietaryTag.balanced],
        allergens: ['Gluten', 'Dairy', 'Sesame'],
        customizationGroups: [_spiceGroup],
      ),

      // 7. Desserts
      MenuItem(
        id: 'vt-des-01',
        name: 'Saffron Pistachio Chia Parfait',
        shortDescription: 'Kesar-soaked chia, mango compote & roasted pistachios',
        description:
            'Naturally sweetened festive dessert crafted with almond milk, Kashmiri saffron strands, Alphonso mango compote, crushed pistachios, and dried rose petals.',
        price: 189,
        imageAsset: 'assets/images/desserts.jpg',
        category: MenuCategory.desserts,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.9,
        ratingCount: 228,
        prepTimeMinutes: 6,
        nutrition: NutritionInfo(
          calories: 240,
          proteinGrams: 7,
          carbsGrams: 26,
          fatGrams: 12,
          fiberGrams: 7,
        ),
        tags: [DietaryTag.veg, DietaryTag.vegan, DietaryTag.glutenFree],
        allergens: ['Tree Nuts'],
      ),
      MenuItem(
        id: 'vt-des-02',
        name: 'Dark Chocolate Almond Date Bites',
        shortDescription: 'Pack of 3 zero-refined-sugar fudge truffles',
        description:
            'Rich 70% dark cacao blended with Medjool dates, roasted almonds, and a pinch of Himalayan sea salt for the cleanest post-meal sweet fix.',
        price: 149,
        imageAsset: 'assets/images/desserts.jpg',
        category: MenuCategory.desserts,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.8,
        ratingCount: 175,
        prepTimeMinutes: 5,
        nutrition: NutritionInfo(
          calories: 215,
          proteinGrams: 6,
          carbsGrams: 22,
          fatGrams: 11,
          fiberGrams: 4,
        ),
        tags: [DietaryTag.veg, DietaryTag.vegan, DietaryTag.glutenFree, DietaryTag.lowCarb],
        allergens: ['Tree Nuts'],
      ),

      // 8. Drinks
      MenuItem(
        id: 'vt-drink-01',
        name: 'Mango Turmeric Glow Smoothie',
        shortDescription: 'Alphonso mango, golden turmeric, chia & 18g protein',
        description:
            'Cold-blended to order with zero refined sugar. Ripe Alphonso mango, coconut milk, raw turmeric, soaked chia seeds, black pepper, and clean vanilla pea protein.',
        price: 189,
        imageAsset: 'assets/images/berry_smoothie.jpg',
        category: MenuCategory.drinks,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.8,
        ratingCount: 196,
        prepTimeMinutes: 8,
        nutrition: NutritionInfo(
          calories: 245,
          proteinGrams: 18,
          carbsGrams: 29,
          fatGrams: 6,
          fiberGrams: 5,
        ),
        tags: [DietaryTag.vegan, DietaryTag.veg, DietaryTag.glutenFree, DietaryTag.highProtein],
        allergens: ['Coconut'],
      ),
      MenuItem(
        id: 'vt-drink-02',
        name: 'Wild Berry Almond Cooler',
        shortDescription: 'Mixed berries, almond milk, Greek yogurt & flaxseed',
        description:
            'Antioxidant-rich afternoon reset blended with wild blueberries, raspberries, chilled almond milk, creamy Greek yogurt, and ground flaxseed.',
        price: 199,
        imageAsset: 'assets/images/berry_smoothie.jpg',
        category: MenuCategory.drinks,
        isVeg: true,
        isSubscriptionEligible: false,
        rating: 4.7,
        ratingCount: 148,
        prepTimeMinutes: 8,
        nutrition: NutritionInfo(
          calories: 220,
          proteinGrams: 14,
          carbsGrams: 26,
          fatGrams: 7,
          fiberGrams: 6,
        ),
        tags: [DietaryTag.veg, DietaryTag.glutenFree, DietaryTag.lowCarb],
        allergens: ['Tree Nuts', 'Dairy'],
      ),
    ];
  }

  @override
  List<PromoBanner> getPromoBanners() {
    return const [
      PromoBanner(
        id: 'promo-sub',
        eyebrow: 'DAILY · WEEKLY · MONTHLY',
        title: 'Flexible Meal Plans Built for You',
        subtitle: 'Choose Daily trial, Weekly routine, or Monthly savings. Pause or swap anytime.',
        ctaLabel: 'View Plans',
        imageAsset: 'assets/images/subscription_banner.jpg',
        isSubscriptionBanner: true,
      ),
      PromoBanner(
        id: 'promo-bowl',
        eyebrow: 'FRESH KITCHEN',
        title: 'Explore All 8 Food Categories',
        subtitle: 'Healthy bowls, soups & salads, main course, breads, rice, chaats, desserts & drinks.',
        ctaLabel: 'Order Now',
        imageAsset: 'assets/images/hero_bowl.jpg',
        couponCode: 'VIBE15',
      ),
      PromoBanner(
        id: 'promo-chaat',
        eyebrow: 'EVENING CRAVINGS',
        title: 'Guilt-Free Chaats & Desserts',
        subtitle: 'Light baked snacks, saffron chia parfaits, and protein smoothies blended fresh.',
        ctaLabel: 'Explore',
        imageAsset: 'assets/images/snacks_chaats.jpg',
        couponCode: 'FRESH50',
      ),
    ];
  }

  @override
  List<Coupon> getAvailableCoupons() {
    return const [
      Coupon(
        code: 'VIBE15',
        title: '15% Off (Sample Coupon)',
        description: 'Up to ₹120 off on orders above ₹349',
        minOrderValue: 349,
        percentOff: 15,
        maxDiscount: 120,
      ),
      Coupon(
        code: 'THRIVE100',
        title: 'Flat ₹100 Off (Sample)',
        description: 'On orders above ₹599 across all categories',
        minOrderValue: 599,
        flatOff: 100,
      ),
      Coupon(
        code: 'FRESH50',
        title: 'Flat ₹50 Off (Sample)',
        description: 'Valid on orders above ₹249',
        minOrderValue: 249,
        flatOff: 50,
      ),
    ];
  }

  @override
  List<KitchenOrder> getInitialOrders() {
    final now = DateTime.now();
    return [
      KitchenOrder(
        id: 'ord-active-01',
        orderNumber: 'VT-8492',
        placedAt: now.subtract(const Duration(minutes: 14)),
        status: OrderStatus.preparing,
        items: const [
          OrderLineItem(
            menuItemId: 'vt-bowl-01',
            name: 'Tandoori Paneer Quinoa Bowl',
            imageAsset: 'assets/images/hero_bowl.jpg',
            isVeg: true,
            quantity: 1,
            unitPrice: 349,
            customizationSummary: 'Tri-Color Quinoa & Herb Mix · Balanced Medium',
          ),
          OrderLineItem(
            menuItemId: 'vt-drink-01',
            name: 'Mango Turmeric Glow Smoothie',
            imageAsset: 'assets/images/berry_smoothie.jpg',
            isVeg: true,
            quantity: 1,
            unitPrice: 189,
          ),
        ],
        deliveryAddressLabel: 'Home · Indiranagar',
        deliverySlot: 'Deliver Now (25–35 min)',
        paymentMethod: 'UPI · ananya@okaxis',
        subtotal: 538,
        packagingFee: 20,
        deliveryFee: 0,
        discount: 80.7,
        gst: 23.87,
        riderTip: 20,
        totalAmount: 521.17,
        isSubscriptionDelivery: false,
        estimatedArrival: '18–22 min',
        riderName: 'Karthik Gowda',
        riderPhone: '+91 98801 44120',
        couponCode: 'VIBE15',
      ),
      KitchenOrder(
        id: 'ord-sub-01',
        orderNumber: 'SUB-3304',
        placedAt: now.subtract(const Duration(days: 1, hours: 1)),
        status: OrderStatus.delivered,
        items: const [
          OrderLineItem(
            menuItemId: 'vt-main-01',
            name: 'Homestyle Nourish Thali',
            imageAsset: 'assets/images/homestyle_thali.jpg',
            isVeg: true,
            quantity: 1,
            unitPrice: 249,
            customizationSummary: 'Weekly Lunch Plan',
          ),
        ],
        deliveryAddressLabel: 'Office · Koramangala 4th Block',
        deliverySlot: 'Lunch (12:30 – 1:30 PM)',
        paymentMethod: 'Prepaid Meal Plan',
        subtotal: 249,
        packagingFee: 0,
        deliveryFee: 0,
        discount: 0,
        gst: 0,
        riderTip: 0,
        totalAmount: 0,
        isSubscriptionDelivery: true,
        estimatedArrival: 'Delivered on time',
      ),
      KitchenOrder(
        id: 'ord-past-01',
        orderNumber: 'VT-8410',
        placedAt: now.subtract(const Duration(days: 4)),
        status: OrderStatus.delivered,
        items: const [
          OrderLineItem(
            menuItemId: 'vt-rice-01',
            name: 'Subz Paneer Dum Pulao',
            imageAsset: 'assets/images/rice_dishes.jpg',
            isVeg: true,
            quantity: 1,
            unitPrice: 279,
            customizationSummary: 'Balanced Medium',
          ),
          OrderLineItem(
            menuItemId: 'vt-des-01',
            name: 'Saffron Pistachio Chia Parfait',
            imageAsset: 'assets/images/desserts.jpg',
            isVeg: true,
            quantity: 1,
            unitPrice: 189,
          ),
        ],
        deliveryAddressLabel: 'Home · Indiranagar',
        deliverySlot: 'Dinner (7:30 – 8:30 PM)',
        paymentMethod: 'HDFC Credit ••4821',
        subtotal: 468,
        packagingFee: 20,
        deliveryFee: 39,
        discount: 50,
        gst: 21.9,
        riderTip: 20,
        totalAmount: 518.9,
        isSubscriptionDelivery: false,
        couponCode: 'FRESH50',
      ),
    ];
  }

  @override
  ActiveSubscription? getInitialSubscription() {
    final today = DateTime.now();
    final baseDay = DateTime(today.year, today.month, today.day);
    return ActiveSubscription(
      id: 'sub-vt-2026-01',
      planName: 'Balanced Everyday · Weekly',
      goal: SubscriptionGoal.balanced,
      duration: PlanDuration.weekly,
      slotPreference: MealSlotPreference.lunch,
      isVegOnly: true,
      startDate: baseDay.subtract(const Duration(days: 2)),
      endDate: baseDay.add(const Duration(days: 5)),
      totalMeals: 7,
      deliveredMeals: 2,
      skippedMeals: 0,
      pricePaid: 1799,
      deliveryAddressLabel: 'Office · Koramangala 4th Block',
      isPaused: false,
      upcomingMeals: [
        ScheduledMeal(
          id: 'sm-1',
          date: baseDay,
          slotLabel: 'Lunch · 12:30 PM',
          menuItemId: 'vt-bowl-01',
          dishName: 'Tandoori Paneer Quinoa Bowl',
          imageAsset: 'assets/images/hero_bowl.jpg',
          isVeg: true,
          calories: 560,
          proteinGrams: 28,
          status: ScheduledMealStatus.delivered,
        ),
        ScheduledMeal(
          id: 'sm-2',
          date: baseDay.add(const Duration(days: 1)),
          slotLabel: 'Lunch · 12:30 PM',
          menuItemId: 'vt-main-01',
          dishName: 'Homestyle Nourish Thali',
          imageAsset: 'assets/images/homestyle_thali.jpg',
          isVeg: true,
          calories: 590,
          proteinGrams: 24,
          status: ScheduledMealStatus.scheduled,
        ),
        ScheduledMeal(
          id: 'sm-3',
          date: baseDay.add(const Duration(days: 2)),
          slotLabel: 'Lunch · 12:30 PM',
          menuItemId: 'vt-bowl-03',
          dishName: 'Sesame Teriyaki Tofu Bowl',
          imageAsset: 'assets/images/teriyaki_tofu_bowl.jpg',
          isVeg: true,
          calories: 475,
          proteinGrams: 26,
          status: ScheduledMealStatus.scheduled,
        ),
        ScheduledMeal(
          id: 'sm-4',
          date: baseDay.add(const Duration(days: 3)),
          slotLabel: 'Lunch · 12:30 PM',
          menuItemId: 'vt-rice-01',
          dishName: 'Subz Paneer Dum Pulao',
          imageAsset: 'assets/images/rice_dishes.jpg',
          isVeg: true,
          calories: 520,
          proteinGrams: 19,
          status: ScheduledMealStatus.scheduled,
        ),
        ScheduledMeal(
          id: 'sm-5',
          date: baseDay.add(const Duration(days: 4)),
          slotLabel: 'Lunch · 12:30 PM',
          menuItemId: 'vt-soup-02',
          dishName: 'Paneer Tikka Crunch Salad',
          imageAsset: 'assets/images/paneer_tikka_bowl.jpg',
          isVeg: true,
          calories: 410,
          proteinGrams: 24,
          status: ScheduledMealStatus.scheduled,
        ),
      ],
    );
  }

  @override
  UserProfile getInitialUserProfile() {
    return const UserProfile(
      id: 'usr-vt-108',
      name: 'Ananya Rao',
      phone: '+91 98452 11904',
      email: 'ananya.rao@email.com',
      memberSince: 'March 2024',
      thrivePoints: 640,
      addresses: [
        DeliveryAddress(
          id: 'addr-1',
          label: 'Home',
          addressLine: '42, 12th Main Road, HAL 2nd Stage',
          area: 'Indiranagar',
          landmark: 'Near CMH Metro Gate B',
          isDefault: true,
        ),
        DeliveryAddress(
          id: 'addr-2',
          label: 'Office',
          addressLine: 'Floor 4, Innov8 Workspace, 80 Feet Rd',
          area: 'Koramangala 4th Block',
          landmark: 'Opposite Sony World Signal',
        ),
      ],
      paymentMethods: [
        SavedPaymentMethod(
          id: 'pm-upi',
          title: 'UPI · ananya@okaxis',
          subtitle: 'Instant payment via Google Pay / PhonePe',
          type: 'upi',
          isDefault: true,
        ),
        SavedPaymentMethod(
          id: 'pm-card',
          title: 'HDFC Credit Card ••4821',
          subtitle: 'Visa · Expires 09/28',
          type: 'card',
        ),
        SavedPaymentMethod(
          id: 'pm-wallet',
          title: 'Thrive Wallet',
          subtitle: 'Balance: ₹420 (Sample)',
          type: 'wallet',
        ),
        SavedPaymentMethod(
          id: 'pm-netbanking',
          title: 'Net Banking',
          subtitle: 'All major Indian banks supported',
          type: 'netbanking',
        ),
        SavedPaymentMethod(
          id: 'pm-cod',
          title: 'Cash / Pay on Delivery',
          subtitle: 'UPI QR or cash at doorstep',
          type: 'cod',
        ),
      ],
      dietaryPreferences: DietaryPreferences(
        vegOnly: false,
        spiceLevel: 'Medium',
        allergens: ['Shellfish'],
      ),
    );
  }

  @override
  SubscriptionQuote calculateSubscriptionQuote({
    required SubscriptionGoal goal,
    required PlanDuration duration,
    required MealSlotPreference slotPreference,
    required bool isVegOnly,
  }) {
    final totalMeals = duration.days * slotPreference.mealsPerDay;
    double basePricePerMeal = switch (goal) {
      SubscriptionGoal.balanced => 299,
      SubscriptionGoal.highProtein => 349,
      SubscriptionGoal.plantPowered => 289,
      SubscriptionGoal.lightLowCarb => 309,
    };
    if (isVegOnly && goal != SubscriptionGoal.plantPowered) {
      basePricePerMeal -= 20;
    }
    final discountedPerMeal =
        (basePricePerMeal * (1 - duration.savingsRate)).roundToDouble();
    final retailTotal = basePricePerMeal * totalMeals;
    final totalPayable = discountedPerMeal * totalMeals;
    final savings = retailTotal - totalPayable;

    return SubscriptionQuote(
      totalMeals: totalMeals,
      basePricePerMeal: basePricePerMeal,
      discountedPricePerMeal: discountedPerMeal,
      retailTotal: retailTotal,
      savingsAmount: savings,
      totalPayable: totalPayable,
    );
  }
}
