import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/order.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/order_notifier.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/veg_badge.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  bool _showSubscriptionOnly = false;

  void _reorder(KitchenOrder order) {
    final menu = ref.read(menuItemsProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    var added = 0;
    for (final line in order.items) {
      final matches = menu.where((m) => m.id == line.menuItemId);
      if (matches.isNotEmpty) {
        cartNotifier.addItem(matches.first, quantity: line.quantity);
        added += line.quantity;
      }
    }
    if (added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $added item(s) from ${order.orderNumber} to cart'),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: AppColors.terracottaLight,
            onPressed: () => context.push('/cart'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allOrders = ref.watch(ordersProvider);
    final cartEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));

    final filtered = allOrders
        .where((o) => o.isSubscriptionDelivery == _showSubscriptionOnly)
        .toList();
    final active = filtered.where((o) => o.isActive).toList();
    final past = filtered.where((o) => !o.isActive).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.oat,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'À la Carte',
                      selected: !_showSubscriptionOnly,
                      onTap: () =>
                          setState(() => _showSubscriptionOnly = false),
                    ),
                  ),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Meal Plan Deliveries',
                      selected: _showSubscriptionOnly,
                      onTap: () => setState(() => _showSubscriptionOnly = true),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _showSubscriptionOnly
                          ? 'No subscription deliveries yet'
                          : 'No orders placed yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      cartEmpty ? 28 : 96,
                    ),
                    children: [
                      if (active.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, top: 4),
                          child: Text(
                            'ACTIVE NOW',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.terracotta,
                                  letterSpacing: 0.9,
                                ),
                          ),
                        ),
                        for (final order in active) ...[
                          _OrderCard(
                            order: order,
                            onTap: () => context.push('/orders/${order.id}'),
                            onReorder: () => _reorder(order),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                      if (past.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, top: 10),
                          child: Text(
                            'PAST DELIVERIES',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.inkTertiary,
                                  letterSpacing: 0.9,
                                ),
                          ),
                        ),
                        for (final order in past) ...[
                          _OrderCard(
                            order: order,
                            onTap: () => context.push('/orders/${order.id}'),
                            onReorder: () => _reorder(order),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.forest : AppColors.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
    required this.onReorder,
  });

  final KitchenOrder order;
  final VoidCallback onTap;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final primaryItem = order.items.first;
    final badgeBg = order.isActive
        ? AppColors.terracottaMuted
        : AppColors.successBg;
    final badgeFg = order.isActive ? AppColors.terracotta : AppColors.success;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: order.isActive ? AppColors.terracotta : AppColors.border,
            width: order.isActive ? 1.2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FoodImage(
                  assetPath: primaryItem.imageAsset,
                  width: 56,
                  height: 56,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              order.orderNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              order.status.label,
                              style: TextStyle(
                                color: badgeFg,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${AppFormatters.dateTime(order.placedAt)} · ${order.deliveryAddressLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    VegBadge(isVeg: item.isVeg, size: 12),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${item.quantity} × ${item.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    order.isSubscriptionDelivery
                        ? 'Covered by Plan'
                        : AppFormatters.inr(
                            order.totalAmount,
                            showDecimals: true,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.forest,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (order.isActive)
                  ElevatedButton.icon(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.forest,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.my_location_rounded, size: 15),
                    label: Text(
                      'Track · ${order.estimatedArrival}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  )
                else if (!order.isSubscriptionDelivery)
                  OutlinedButton.icon(
                    onPressed: onReorder,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.replay_rounded, size: 15),
                    label: const Text(
                      'Reorder',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
