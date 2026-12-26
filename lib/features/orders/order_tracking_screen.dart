import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/delivery.dart';
import '../../domain/models/order.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/order_notifier.dart';
import '../../shared/widgets/veg_badge.dart';
import 'widgets/delivery_map_view.dart';
import 'widgets/delivery_partner_card.dart';

class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  DeliveryMode _demoMode = DeliveryMode.internalFleet;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final matches = orders.where((o) => o.id == widget.orderId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order not found')),
      );
    }
    final order = matches.first;
    final currentStep = order.status.stepIndex;
    final snapshot = ref
        .read(deliveryTrackingServiceProvider)
        .buildSnapshot(order, overrideMode: _demoMode);

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.orderNumber}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Google Maps-ready live tracking map
          DeliveryMapView(snapshot: snapshot),
          const SizedBox(height: 14),
          // Status Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: order.status.isCompleted
                  ? AppColors.forest
                  : AppColors.forestDeep,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: order.status.isCompleted
                            ? AppColors.success
                            : AppColors.terracotta,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status.isCompleted
                            ? 'COMPLETED'
                            : 'LIVE TRACKING',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      order.estimatedArrival,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  order.status.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  order.status.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                  ),
                ),
                if (order.isActive) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(ordersProvider.notifier)
                        .advanceOrderStatus(order.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.fast_forward_rounded, size: 16),
                    label: const Text(
                      'Simulate Next Status (Demo)',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Modular Delivery Partner Card (supports internal fleet & 3rd-party)
          if (snapshot.partner != null && !order.status.isCompleted) ...[
            const SizedBox(height: 14),
            DeliveryPartnerCard(
              partner: snapshot.partner!,
              onToggleModeDemo: () {
                setState(() {
                  _demoMode = _demoMode == DeliveryMode.internalFleet
                      ? DeliveryMode.thirdPartyProvider
                      : DeliveryMode.internalFleet;
                });
              },
            ),
          ],
          const SizedBox(height: 14),
          // 5-Step Kitchen Pipeline
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kitchen & Delivery Progress',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < OrderStatus.values.length; i++)
                  _PipelineStep(
                    status: OrderStatus.values[i],
                    isCompleted: i < currentStep || order.status.isCompleted,
                    isCurrent: i == currentStep && !order.status.isCompleted,
                    isLast: i == OrderStatus.values.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Receipt Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: VegBadge(isVeg: item.isVeg, size: 13),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.quantity} × ${item.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              if (item.customizationSummary.isNotEmpty)
                                Text(
                                  item.customizationSummary,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.inkTertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormatters.inr(item.lineTotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 18),
                _ReceiptRow('Delivery To', order.deliveryAddressLabel),
                _ReceiptRow('Window', order.deliverySlot),
                _ReceiptRow('Payment', order.paymentMethod),
                if (!order.isSubscriptionDelivery) ...[
                  const Divider(height: 18),
                  _ReceiptRow(
                    'Subtotal',
                    AppFormatters.inr(order.subtotal, showDecimals: true),
                  ),
                  _ReceiptRow(
                    'Packaging',
                    AppFormatters.inr(order.packagingFee, showDecimals: true),
                  ),
                  _ReceiptRow(
                    'Delivery',
                    order.deliveryFee == 0
                        ? 'FREE'
                        : AppFormatters.inr(
                            order.deliveryFee,
                            showDecimals: true,
                          ),
                  ),
                  if (order.discount > 0)
                    _ReceiptRow(
                      'Discount (${order.couponCode ?? 'Offer'})',
                      '-${AppFormatters.inr(order.discount, showDecimals: true)}',
                    ),
                  _ReceiptRow(
                    'GST (5%)',
                    AppFormatters.inr(order.gst, showDecimals: true),
                  ),
                  if (order.riderTip > 0)
                    _ReceiptRow(
                      'Rider Tip',
                      AppFormatters.inr(order.riderTip, showDecimals: true),
                    ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Paid',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ),
                      ),
                      Text(
                        AppFormatters.inr(
                          order.totalAmount,
                          showDecimals: true,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          color: AppColors.forest,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PipelineStep extends StatelessWidget {
  const _PipelineStep({
    required this.status,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLast,
  });

  final OrderStatus status;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final dotColor = isCompleted
        ? AppColors.forest
        : isCurrent
            ? AppColors.terracotta
            : AppColors.oatDark;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isCompleted || isCurrent ? dotColor : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: dotColor, width: 2),
                ),
                child: isCompleted
                    ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                    : isCurrent
                        ? const Icon(Icons.circle, size: 8, color: Colors.white)
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.forest : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isCompleted || isCurrent
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isCompleted || isCurrent
                          ? AppColors.ink
                          : AppColors.inkTertiary,
                    ),
                  ),
                  Text(
                    status.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
