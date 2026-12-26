import 'menu_item.dart';

class CartItem {
  const CartItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    this.selectedOptions = const [],
    this.kitchenNote = '',
  });

  final String id;
  final MenuItem menuItem;
  final int quantity;
  final List<CustomizationOption> selectedOptions;
  final String kitchenNote;

  double get unitPrice {
    final extras = selectedOptions.fold<double>(
      0,
      (sum, option) => sum + option.priceDelta,
    );
    return menuItem.price + extras;
  }

  double get totalPrice => unitPrice * quantity;

  String get customizationSummary =>
      selectedOptions.map((o) => o.label).join(' · ');

  CartItem copyWith({
    int? quantity,
    List<CustomizationOption>? selectedOptions,
    String? kitchenNote,
  }) {
    return CartItem(
      id: id,
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      kitchenNote: kitchenNote ?? this.kitchenNote,
    );
  }
}

class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.description,
    required this.minOrderValue,
    this.percentOff = 0,
    this.flatOff = 0,
    this.maxDiscount = 0,
  });

  final String code;
  final String title;
  final String description;
  final double minOrderValue;
  final double percentOff;
  final double flatOff;
  final double maxDiscount;

  double computeDiscount(double subtotal) {
    if (subtotal < minOrderValue) return 0;
    if (flatOff > 0) return flatOff.clamp(0, subtotal);
    final raw = subtotal * (percentOff / 100);
    if (maxDiscount > 0) return raw.clamp(0, maxDiscount);
    return raw;
  }
}

class BillSummary {
  const BillSummary({
    required this.itemSubtotal,
    required this.packagingFee,
    required this.deliveryFee,
    required this.discount,
    required this.gst,
    required this.riderTip,
    required this.grandTotal,
  });

  final double itemSubtotal;
  final double packagingFee;
  final double deliveryFee;
  final double discount;
  final double gst;
  final double riderTip;
  final double grandTotal;
}
