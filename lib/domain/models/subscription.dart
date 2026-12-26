enum SubscriptionGoal {
  balanced(
    'Balanced Everyday',
    'Well-rounded home-style Indian & global meals',
    '500–620 kcal',
    '22–28g protein',
  ),
  highProtein(
    'High-Protein Fitness',
    'Macro-balanced bowls built for muscle & energy',
    '580–700 kcal',
    '36–46g protein',
  ),
  plantPowered(
    'Plant-Powered Veg',
    '100% vegetarian & vegan chef-crafted nourishment',
    '460–580 kcal',
    '20–26g protein',
  ),
  lightLowCarb(
    'Light & Low-Carb',
    'Smart millet & greens for light lunches or dinners',
    '380–460 kcal',
    '24–32g protein',
  );

  const SubscriptionGoal(
    this.title,
    this.description,
    this.calorieRange,
    this.proteinRange,
  );

  final String title;
  final String description;
  final String calorieRange;
  final String proteinRange;
}

enum MealSlotPreference {
  lunch('Lunch Only', '12:30 – 1:30 PM', 1),
  dinner('Dinner Only', '7:30 – 8:30 PM', 1),
  both('Lunch + Dinner', '12:30 PM & 7:30 PM', 2);

  const MealSlotPreference(this.label, this.timing, this.mealsPerDay);
  final String label;
  final String timing;
  final int mealsPerDay;
}

/// Exact required meal plan tiers: Daily, Weekly, and Monthly.
enum PlanDuration {
  daily('Daily', 1, 'Try a single day', 0.0),
  weekly('Weekly', 7, 'Full 7-day routine', 0.10),
  monthly('Monthly', 30, 'Best value plan', 0.22);

  const PlanDuration(this.label, this.days, this.subtitle, this.savingsRate);
  final String label;
  final int days;
  final String subtitle;
  final double savingsRate;
}

enum ScheduledMealStatus {
  scheduled('Scheduled'),
  delivered('Delivered'),
  skipped('Skipped'),
  paused('Paused');

  const ScheduledMealStatus(this.label);
  final String label;
}

class ScheduledMeal {
  const ScheduledMeal({
    required this.id,
    required this.date,
    required this.slotLabel,
    required this.menuItemId,
    required this.dishName,
    required this.imageAsset,
    required this.isVeg,
    required this.calories,
    required this.proteinGrams,
    required this.status,
  });

  final String id;
  final DateTime date;
  final String slotLabel;
  final String menuItemId;
  final String dishName;
  final String imageAsset;
  final bool isVeg;
  final int calories;
  final int proteinGrams;
  final ScheduledMealStatus status;

  ScheduledMeal copyWith({
    String? menuItemId,
    String? dishName,
    String? imageAsset,
    bool? isVeg,
    int? calories,
    int? proteinGrams,
    ScheduledMealStatus? status,
  }) {
    return ScheduledMeal(
      id: id,
      date: date,
      slotLabel: slotLabel,
      menuItemId: menuItemId ?? this.menuItemId,
      dishName: dishName ?? this.dishName,
      imageAsset: imageAsset ?? this.imageAsset,
      isVeg: isVeg ?? this.isVeg,
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      status: status ?? this.status,
    );
  }
}

class ActiveSubscription {
  const ActiveSubscription({
    required this.id,
    required this.planName,
    required this.goal,
    required this.duration,
    required this.slotPreference,
    required this.isVegOnly,
    required this.startDate,
    required this.endDate,
    required this.totalMeals,
    required this.deliveredMeals,
    required this.skippedMeals,
    required this.pricePaid,
    required this.deliveryAddressLabel,
    required this.isPaused,
    required this.upcomingMeals,
  });

  final String id;
  final String planName;
  final SubscriptionGoal goal;
  final PlanDuration duration;
  final MealSlotPreference slotPreference;
  final bool isVegOnly;
  final DateTime startDate;
  final DateTime endDate;
  final int totalMeals;
  final int deliveredMeals;
  final int skippedMeals;
  final double pricePaid;
  final String deliveryAddressLabel;
  final bool isPaused;
  final List<ScheduledMeal> upcomingMeals;

  int get remainingMeals =>
      (totalMeals - deliveredMeals - skippedMeals).clamp(0, totalMeals);

  double get progress => totalMeals == 0 ? 0 : deliveredMeals / totalMeals;

  double get perMealPrice => totalMeals == 0 ? 0 : pricePaid / totalMeals;

  ActiveSubscription copyWith({
    bool? isPaused,
    int? skippedMeals,
    List<ScheduledMeal>? upcomingMeals,
    String? deliveryAddressLabel,
  }) {
    return ActiveSubscription(
      id: id,
      planName: planName,
      goal: goal,
      duration: duration,
      slotPreference: slotPreference,
      isVegOnly: isVegOnly,
      startDate: startDate,
      endDate: endDate,
      totalMeals: totalMeals,
      deliveredMeals: deliveredMeals,
      skippedMeals: skippedMeals ?? this.skippedMeals,
      pricePaid: pricePaid,
      deliveryAddressLabel: deliveryAddressLabel ?? this.deliveryAddressLabel,
      isPaused: isPaused ?? this.isPaused,
      upcomingMeals: upcomingMeals ?? this.upcomingMeals,
    );
  }
}

class SubscriptionQuote {
  const SubscriptionQuote({
    required this.totalMeals,
    required this.basePricePerMeal,
    required this.discountedPricePerMeal,
    required this.retailTotal,
    required this.savingsAmount,
    required this.totalPayable,
  });

  final int totalMeals;
  final double basePricePerMeal;
  final double discountedPricePerMeal;
  final double retailTotal;
  final double savingsAmount;
  final double totalPayable;
}
