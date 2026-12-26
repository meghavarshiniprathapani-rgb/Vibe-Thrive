import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/menu_item.dart';
import '../../domain/models/subscription.dart';
import 'app_providers.dart';

class SubscriptionNotifier extends Notifier<ActiveSubscription?> {
  @override
  ActiveSubscription? build() {
    return ref.watch(kitchenRepositoryProvider).getInitialSubscription();
  }

  void togglePause() {
    final current = state;
    if (current == null) return;
    final nextPaused = !current.isPaused;
    final updatedMeals = current.upcomingMeals.map((meal) {
      if (meal.status == ScheduledMealStatus.delivered) return meal;
      return meal.copyWith(
        status: nextPaused
            ? ScheduledMealStatus.paused
            : ScheduledMealStatus.scheduled,
      );
    }).toList();
    state = current.copyWith(isPaused: nextPaused, upcomingMeals: updatedMeals);
  }

  void toggleSkipMeal(String scheduledMealId) {
    final current = state;
    if (current == null) return;
    int skipDelta = 0;
    final updatedMeals = current.upcomingMeals.map((meal) {
      if (meal.id != scheduledMealId) return meal;
      if (meal.status == ScheduledMealStatus.delivered) return meal;
      if (meal.status == ScheduledMealStatus.skipped) {
        skipDelta = -1;
        return meal.copyWith(status: ScheduledMealStatus.scheduled);
      } else {
        skipDelta = 1;
        return meal.copyWith(status: ScheduledMealStatus.skipped);
      }
    }).toList();
    state = current.copyWith(
      upcomingMeals: updatedMeals,
      skippedMeals: (current.skippedMeals + skipDelta).clamp(0, current.totalMeals),
    );
  }

  void swapMeal({required String scheduledMealId, required MenuItem newDish}) {
    final current = state;
    if (current == null) return;
    final updatedMeals = current.upcomingMeals.map((meal) {
      if (meal.id != scheduledMealId) return meal;
      return meal.copyWith(
        menuItemId: newDish.id,
        dishName: newDish.name,
        imageAsset: newDish.imageAsset,
        isVeg: newDish.isVeg,
        calories: newDish.nutrition.calories,
        proteinGrams: newDish.nutrition.proteinGrams,
        status: ScheduledMealStatus.scheduled,
      );
    }).toList();
    state = current.copyWith(upcomingMeals: updatedMeals);
  }

  void startNewSubscription({
    required SubscriptionGoal goal,
    required PlanDuration duration,
    required MealSlotPreference slotPreference,
    required bool isVegOnly,
    required String addressLabel,
    required SubscriptionQuote quote,
  }) {
    final menu = ref
        .read(menuItemsProvider)
        .where((m) => m.isSubscriptionEligible && (!isVegOnly || m.isVeg))
        .toList();
    final today = DateTime.now();
    final baseDay = DateTime(today.year, today.month, today.day);
    final upcoming = <ScheduledMeal>[];
    final previewDays = duration.days.clamp(1, 7);

    for (var i = 0; i < previewDays; i++) {
      final dish = menu[i % menu.length];
      upcoming.add(
        ScheduledMeal(
          id: 'sm-new-$i',
          date: baseDay.add(Duration(days: i + 1)),
          slotLabel: slotPreference == MealSlotPreference.dinner
              ? 'Dinner · 7:30 PM'
              : slotPreference == MealSlotPreference.both
                  ? 'Lunch & Dinner'
                  : 'Lunch · 12:30 PM',
          menuItemId: dish.id,
          dishName: dish.name,
          imageAsset: dish.imageAsset,
          isVeg: dish.isVeg,
          calories: dish.nutrition.calories,
          proteinGrams: dish.nutrition.proteinGrams,
          status: ScheduledMealStatus.scheduled,
        ),
      );
    }

    state = ActiveSubscription(
      id: 'sub-${today.millisecondsSinceEpoch}',
      planName: '${goal.title} · ${duration.label}',
      goal: goal,
      duration: duration,
      slotPreference: slotPreference,
      isVegOnly: isVegOnly,
      startDate: baseDay.add(const Duration(days: 1)),
      endDate: baseDay.add(Duration(days: duration.days + 1)),
      totalMeals: quote.totalMeals,
      deliveredMeals: 0,
      skippedMeals: 0,
      pricePaid: quote.totalPayable,
      deliveryAddressLabel: addressLabel,
      isPaused: false,
      upcomingMeals: upcoming,
    );
  }
}

final subscriptionProvider =
    NotifierProvider<SubscriptionNotifier, ActiveSubscription?>(
  SubscriptionNotifier.new,
);
