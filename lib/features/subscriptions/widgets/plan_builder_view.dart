import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/subscription.dart';
import '../../../shared/state/app_providers.dart';
import '../../../shared/state/profile_notifier.dart';
import '../../../shared/state/subscription_notifier.dart';

class PlanBuilderView extends ConsumerStatefulWidget {
  const PlanBuilderView({
    super.key,
    required this.bottomPadding,
    required this.onPlanActivated,
    this.initialDuration = PlanDuration.weekly,
  });

  final double bottomPadding;
  final VoidCallback onPlanActivated;
  final PlanDuration initialDuration;

  @override
  ConsumerState<PlanBuilderView> createState() => _PlanBuilderViewState();
}

class _PlanBuilderViewState extends ConsumerState<PlanBuilderView> {
  SubscriptionGoal _goal = SubscriptionGoal.balanced;
  MealSlotPreference _slot = MealSlotPreference.lunch;
  late PlanDuration _duration;
  bool _isVegOnly = true;

  @override
  void initState() {
    super.initState();
    _duration = widget.initialDuration;
  }

  @override
  void didUpdateWidget(covariant PlanBuilderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDuration != widget.initialDuration) {
      _duration = widget.initialDuration;
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(kitchenRepositoryProvider);
    final profile = ref.watch(profileProvider);
    final effectiveVeg = _goal == SubscriptionGoal.plantPowered || _isVegOnly;

    final quote = repo.calculateSubscriptionQuote(
      goal: _goal,
      duration: _duration,
      slotPreference: _slot,
      isVegOnly: effectiveVeg,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 6, 16, widget.bottomPadding),
      children: [
        // Editorial Header Banner
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 146),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/subscription_banner.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppColors.forestDeep.withValues(alpha: 0.92),
                          AppColors.forestDeep.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'FLEXIBLE SUBSCRIPTIONS',
                        style: TextStyle(
                          color: AppColors.terracottaLight,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Consistent meals,\nzero daily hassle.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Swap dishes, skip days or pause anytime.',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '1. Choose Your Meal Track',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        for (final goal in SubscriptionGoal.values) ...[
          InkWell(
            onTap: () => setState(() => _goal = goal),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _goal == goal ? AppColors.forest : AppColors.border,
                  width: _goal == goal ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          goal.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${goal.calorieRange} · ${goal.proteinRange}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _goal == goal
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: _goal == goal
                        ? AppColors.forest
                        : AppColors.inkTertiary,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        // Veg preference toggle
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: SwitchListTile(
            title: const Text(
              '100% Vegetarian Meals',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              _goal == SubscriptionGoal.plantPowered
                  ? 'Included automatically in Plant-Powered Veg'
                  : 'Save ₹25 per meal on vegetarian rotations',
              style: const TextStyle(fontSize: 12),
            ),
            activeThumbColor: AppColors.veg,
            value: effectiveVeg,
            onChanged: _goal == SubscriptionGoal.plantPowered
                ? null
                : (v) => setState(() => _isVegOnly = v),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '2. Delivery Slot',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Row(
          children: MealSlotPreference.values.map((slot) {
            final selected = _slot == slot;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: slot == MealSlotPreference.both ? 0 : 8,
                ),
                child: InkWell(
                  onTap: () => setState(() => _slot = slot),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.forest : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.forest : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          slot.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${slot.mealsPerDay}/day',
                          style: TextStyle(
                            fontSize: 11,
                            color: selected
                                ? Colors.white70
                                : AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Text(
          '3. Plan Duration',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Row(
          children: PlanDuration.values.map((dur) {
            final selected = _duration == dur;
            final percent = (dur.savingsRate * 100).round();
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: dur == PlanDuration.monthly ? 0 : 8,
                ),
                child: InkWell(
                  onTap: () => setState(() => _duration = dur),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.forest : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.forest : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.terracotta
                                : AppColors.terracottaMuted,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            percent == 0 ? 'TRIAL' : 'SAVE $percent%',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? Colors.white
                                  : AppColors.terracotta,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dur.label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                        ),
                        Text(
                          dur.days == 1 ? '1 day' : '${dur.days} days',
                          style: TextStyle(
                            fontSize: 11,
                            color: selected
                                ? Colors.white70
                                : AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Price Quote Summary Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.forest, width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${quote.totalMeals} chef-curated meals',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${AppFormatters.inr(quote.discountedPricePerMeal)}/meal',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Subscription savings vs à la carte',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  Text(
                    '-${AppFormatters.inr(quote.savingsAmount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Plan Total',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            AppFormatters.inr(quote.totalPayable),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.forest,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppFormatters.inr(quote.retailTotal),
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.inkTertiary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(subscriptionProvider.notifier)
                          .startNewSubscription(
                            goal: _goal,
                            duration: _duration,
                            slotPreference: _slot,
                            isVegOnly: effectiveVeg,
                            addressLabel: profile.defaultAddress.shortSummary,
                            quote: quote,
                          );
                      ref.read(profileProvider.notifier).earnPoints(150);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${_goal.title} plan activated! +150 Thrive Points earned.',
                          ),
                        ),
                      );
                      widget.onPlanActivated();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.terracotta,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    child: const Text('Start Plan'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Free scheduled delivery to ${profile.defaultAddress.shortSummary} · Zero packaging fee',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.inkTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
