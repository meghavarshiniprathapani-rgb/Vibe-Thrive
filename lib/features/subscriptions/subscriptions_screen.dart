import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/subscription_notifier.dart';
import 'widgets/active_subscription_view.dart';
import 'widgets/plan_builder_view.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  bool _showBuilder = false;

  @override
  Widget build(BuildContext context) {
    final activeSub = ref.watch(subscriptionProvider);
    final cartEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));
    final viewingBuilder = activeSub == null || _showBuilder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Plans'),
        actions: [
          if (activeSub != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: () => setState(() => _showBuilder = !_showBuilder),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.terracotta,
                ),
                child: Text(
                  viewingBuilder ? 'My Active Plan' : 'New / Change Plan',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
      body: viewingBuilder
          ? PlanBuilderView(
              bottomPadding: cartEmpty ? 28 : 96,
              onPlanActivated: () => setState(() => _showBuilder = false),
            )
          : ActiveSubscriptionView(
              subscription: activeSub,
              bottomPadding: cartEmpty ? 28 : 96,
            ),
    );
  }
}
