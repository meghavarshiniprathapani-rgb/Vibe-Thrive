import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/order.dart';
import 'app_providers.dart';
import 'cart_notifier.dart';

class OrdersNotifier extends Notifier<List<KitchenOrder>> {
  @override
  List<KitchenOrder> build() {
    return ref.watch(kitchenRepositoryProvider).getInitialOrders();
  }

  KitchenOrder placeOrder({
    required CartState cart,
    required String addressLabel,
    required String paymentMethod,
  }) {
    final bill = cart.billSummary;
    final now = DateTime.now();
    final number = 'VT-${8500 + state.length + 1}';

    final order = KitchenOrder(
      id: 'ord-${now.millisecondsSinceEpoch}',
      orderNumber: number,
      placedAt: now,
      status: OrderStatus.confirmed,
      items: cart.items
          .map(
            (i) => OrderLineItem(
              menuItemId: i.menuItem.id,
              name: i.menuItem.name,
              imageAsset: i.menuItem.imageAsset,
              isVeg: i.menuItem.isVeg,
              quantity: i.quantity,
              unitPrice: i.unitPrice,
              customizationSummary: i.customizationSummary,
            ),
          )
          .toList(),
      deliveryAddressLabel: addressLabel,
      deliverySlot: cart.selectedDeliverySlot,
      paymentMethod: paymentMethod,
      subtotal: bill.itemSubtotal,
      packagingFee: bill.packagingFee,
      deliveryFee: bill.deliveryFee,
      discount: bill.discount,
      gst: bill.gst,
      riderTip: bill.riderTip,
      totalAmount: bill.grandTotal,
      isSubscriptionDelivery: false,
      estimatedArrival: cart.selectedDeliverySlot.startsWith('Deliver Now')
          ? '25–32 min'
          : 'Scheduled',
      riderName: 'Karthik Gowda',
      riderPhone: '+91 98801 44120',
      couponCode: cart.appliedCoupon?.code,
    );

    state = [order, ...state];
    return order;
  }

  /// Advances a live order through the kitchen pipeline for demoing real-time tracking.
  void advanceOrderStatus(String orderId) {
    state = state.map((order) {
      if (order.id != orderId || order.status.isCompleted) return order;
      final nextIndex = order.status.stepIndex + 1;
      final nextStatus = OrderStatus.values[nextIndex];
      final nextEta = switch (nextStatus) {
        OrderStatus.confirmed => '25–30 min',
        OrderStatus.preparing => '18–22 min',
        OrderStatus.packed => '12–16 min',
        OrderStatus.outForDelivery => '6–9 min',
        OrderStatus.delivered => 'Delivered',
      };
      return order.copyWith(status: nextStatus, estimatedArrival: nextEta);
    }).toList();
  }
}

final ordersProvider =
    NotifierProvider<OrdersNotifier, List<KitchenOrder>>(OrdersNotifier.new);
