import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/menu_item.dart';
import '../../../domain/models/subscription.dart';
import '../../../shared/state/app_providers.dart';
import '../../../shared/state/subscription_notifier.dart';
import '../../../shared/widgets/food_image.dart';
import '../../../shared/widgets/macro_pill.dart';
import '../../../shared/widgets/veg_badge.dart';

class ActiveSubscriptionView extends ConsumerWidget {
  const ActiveSubscriptionView({
    super.key,
    required this.subscription,
    required this.bottomPadding,
  });

  final ActiveSubscription subscription;
  final double bottomPadding;

  void _showSwapSheet(
    BuildContext context,
    WidgetRef ref,
    ScheduledMeal meal,
  ) {
    final options = ref
        .read(menuItemsProvider)
        .where(
          (m) =>
              m.isSubscriptionEligible &&
              (!subscription.isVegOnly || m.isVeg) &&
              m.id != meal.menuItemId,
        )
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.oatDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Swap Meal · ${AppFormatters.fullDate(meal.date)}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Replacing "${meal.dishName}" at no extra cost',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                itemCount: options.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final MenuItem dish = options[idx];
                  return InkWell(
                    onTap: () {
                      ref.read(subscriptionProvider.notifier).swapMeal(
                            scheduledMealId: meal.id,
                            newDish: dish,
                          );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Swapped ${AppFormatters.dayMonth(meal.date)} to ${dish.name}',
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          FoodImage(
                            assetPath: dish.imageAsset,
                            width: 64,
                            height: 64,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VegBadge(isVeg: dish.isVeg, size: 13),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        dish.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    MacroPill(
                                      label: '${dish.nutrition.proteinGrams}g P',
                                      backgroundColor: AppColors.forestMuted,
                                      foregroundColor: AppColors.forest,
                                    ),
                                    const SizedBox(width: 6),
                                    MacroPill(
                                      label: '${dish.nutrition.calories} kcal',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.swap_horiz_rounded,
                            color: AppColors.terracotta,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = subscription;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 6, 16, bottomPadding),
      children: [
        // Active Plan Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: sub.isPaused ? AppColors.ink : AppColors.forest,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: sub.isPaused
                                ? AppColors.warning
                                : AppColors.terracotta,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            sub.isPaused ? 'PAUSED' : 'ACTIVE PLAN',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          sub.planName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${sub.slotPreference.label} (${sub.slotPreference.timing})',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'To: ${sub.deliveryAddressLabel}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 78,
                    height: 78,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: sub.progress,
                          strokeWidth: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.terracottaLight,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${sub.remainingMeals}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              'left',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _MetricPill('Delivered', '${sub.deliveredMeals}'),
                  const SizedBox(width: 8),
                  _MetricPill('Skipped', '${sub.skippedMeals}'),
                  const SizedBox(width: 8),
                  _MetricPill('Per Meal', AppFormatters.inr(sub.perMealPrice)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(subscriptionProvider.notifier).togglePause();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              sub.isPaused
                                  ? 'Subscription resumed! Upcoming meals restored.'
                                  : 'Subscription paused. No meals will be dispatched.',
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      icon: Icon(
                        sub.isPaused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        size: 18,
                      ),
                      label: Text(sub.isPaused ? 'Resume Plan' : 'Pause Plan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Cutoff Policy Notice
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.warningBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: AppColors.warning),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppConstants.swapCutoffNote,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Upcoming Meal Schedule',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${AppFormatters.dayMonth(sub.startDate)} – ${AppFormatters.dayMonth(sub.endDate)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final meal in sub.upcomingMeals) ...[
          _ScheduledMealCard(
            meal: meal,
            onSwap: () => _showSwapSheet(context, ref, meal),
            onToggleSkip: () => ref
                .read(subscriptionProvider.notifier)
                .toggleSkipMeal(meal.id),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledMealCard extends StatelessWidget {
  const _ScheduledMealCard({
    required this.meal,
    required this.onSwap,
    required this.onToggleSkip,
  });

  final ScheduledMeal meal;
  final VoidCallback onSwap;
  final VoidCallback onToggleSkip;

  @override
  Widget build(BuildContext context) {
    final isDelivered = meal.status == ScheduledMealStatus.delivered;
    final isSkipped = meal.status == ScheduledMealStatus.skipped;
    final isPaused = meal.status == ScheduledMealStatus.paused;

    final badgeColor = switch (meal.status) {
      ScheduledMealStatus.delivered => AppColors.success,
      ScheduledMealStatus.skipped => AppColors.inkTertiary,
      ScheduledMealStatus.paused => AppColors.warning,
      ScheduledMealStatus.scheduled => AppColors.forest,
    };
    final badgeBg = switch (meal.status) {
      ScheduledMealStatus.delivered => AppColors.successBg,
      ScheduledMealStatus.skipped => AppColors.oat,
      ScheduledMealStatus.paused => AppColors.warningBg,
      ScheduledMealStatus.scheduled => AppColors.forestMuted,
    };

    return Opacity(
      opacity: isSkipped || isPaused ? 0.65 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.oat,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        AppFormatters.shortDay(meal.date).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      Text(
                        '${meal.date.day}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FoodImage(
                  assetPath: meal.imageAsset,
                  width: 54,
                  height: 54,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VegBadge(isVeg: meal.isVeg, size: 12),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              meal.status.label,
                              style: TextStyle(
                                color: badgeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meal.dishName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${meal.proteinGrams}g protein · ${meal.calories} kcal',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isDelivered && !isPaused) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isSkipped ? null : onSwap,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.forest,
                      ),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                      label: const Text(
                        'Swap Dish',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onToggleSkip,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        side: BorderSide(
                          color: isSkipped
                              ? AppColors.forest
                              : AppColors.terracotta.withValues(alpha: 0.4),
                        ),
                        foregroundColor: isSkipped
                            ? AppColors.forest
                            : AppColors.terracotta,
                      ),
                      icon: Icon(
                        isSkipped
                            ? Icons.restore_rounded
                            : Icons.event_busy_outlined,
                        size: 16,
                      ),
                      label: Text(
                        isSkipped ? 'Restore Day' : 'Skip Day',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
