enum OrderStatus {
  confirmed('Order Confirmed', 'Kitchen received your order'),
  preparing('Freshly Prepared', 'Chefs are cooking to order'),
  packed('Quality Check & Packed', 'Sealed warm in eco kraft boxes'),
  outForDelivery('Out for Delivery', 'Delivery partner is on the way'),
  delivered('Delivered', 'Enjoy your wholesome meal');

  const OrderStatus(this.label, this.description);
  final String label;
  final String description;

  int get stepIndex => OrderStatus.values.indexOf(this);
  bool get isCompleted => this == OrderStatus.delivered;
}

class OrderLineItem {
  const OrderLineItem({
    required this.menuItemId,
    required this.name,
    required this.imageAsset,
    required this.isVeg,
    required this.quantity,
    required this.unitPrice,
    this.customizationSummary = '',
  });

  final String menuItemId;
  final String name;
  final String imageAsset;
  final bool isVeg;
  final int quantity;
  final double unitPrice;
  final String customizationSummary;

  double get lineTotal => unitPrice * quantity;
}

class KitchenOrder {
  const KitchenOrder({
    required this.id,
    required this.orderNumber,
    required this.placedAt,
    required this.status,
    required this.items,
    required this.deliveryAddressLabel,
    required this.deliverySlot,
    required this.paymentMethod,
    required this.subtotal,
    required this.packagingFee,
    required this.deliveryFee,
    required this.discount,
    required this.gst,
    required this.riderTip,
    required this.totalAmount,
    required this.isSubscriptionDelivery,
    this.estimatedArrival = '25–30 min',
    this.riderName,
    this.riderPhone,
    this.couponCode,
  });

  final String id;
  final String orderNumber;
  final DateTime placedAt;
  final OrderStatus status;
  final List<OrderLineItem> items;
  final String deliveryAddressLabel;
  final String deliverySlot;
  final String paymentMethod;
  final double subtotal;
  final double packagingFee;
  final double deliveryFee;
  final double discount;
  final double gst;
  final double riderTip;
  final double totalAmount;
  final bool isSubscriptionDelivery;
  final String estimatedArrival;
  final String? riderName;
  final String? riderPhone;
  final String? couponCode;

  bool get isActive => !status.isCompleted;

  int get totalItemCount => items.fold(0, (sum, i) => sum + i.quantity);

  KitchenOrder copyWith({OrderStatus? status, String? estimatedArrival}) {
    return KitchenOrder(
      id: id,
      orderNumber: orderNumber,
      placedAt: placedAt,
      status: status ?? this.status,
      items: items,
      deliveryAddressLabel: deliveryAddressLabel,
      deliverySlot: deliverySlot,
      paymentMethod: paymentMethod,
      subtotal: subtotal,
      packagingFee: packagingFee,
      deliveryFee: deliveryFee,
      discount: discount,
      gst: gst,
      riderTip: riderTip,
      totalAmount: totalAmount,
      isSubscriptionDelivery: isSubscriptionDelivery,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      riderName: riderName,
      riderPhone: riderPhone,
      couponCode: couponCode,
    );
  }
}
