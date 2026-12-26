import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/models/menu_item.dart';

class CartState {
  const CartState({
    this.items = const [],
    this.appliedCoupon,
    this.cutleryRequested = false,
    this.riderTip = 0,
    this.selectedDeliverySlot = 'Deliver Now (25–35 min)',
    this.kitchenNote = '',
  });

  final List<CartItem> items;
  final Coupon? appliedCoupon;
  final bool cutleryRequested;
  final int riderTip;
  final String selectedDeliverySlot;
  final String kitchenNote;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  BillSummary get billSummary {
    final sub = subtotal;
    if (sub == 0) {
      return const BillSummary(
        itemSubtotal: 0,
        packagingFee: 0,
        deliveryFee: 0,
        discount: 0,
        gst: 0,
        riderTip: 0,
        grandTotal: 0,
      );
    }
    final packaging = AppConstants.packagingFee;
    final delivery = sub >= AppConstants.freeDeliveryThreshold
        ? 0.0
        : AppConstants.standardDeliveryFee;
    final discount = appliedCoupon?.computeDiscount(sub) ?? 0.0;
    final taxable = (sub - discount + packaging).clamp(0.0, double.infinity);
    final gst = taxable * AppConstants.gstRate;
    final tip = riderTip.toDouble();
    final total = taxable + gst + delivery + tip;

    return BillSummary(
      itemSubtotal: sub,
      packagingFee: packaging,
      deliveryFee: delivery,
      discount: discount,
      gst: gst,
      riderTip: tip,
      grandTotal: total,
    );
  }

  int quantityForDish(String menuItemId) {
    return items
        .where((i) => i.menuItem.id == menuItemId)
        .fold(0, (sum, i) => sum + i.quantity);
  }

  CartState copyWith({
    List<CartItem>? items,
    Coupon? appliedCoupon,
    bool clearCoupon = false,
    bool? cutleryRequested,
    int? riderTip,
    String? selectedDeliverySlot,
    String? kitchenNote,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      cutleryRequested: cutleryRequested ?? this.cutleryRequested,
      riderTip: riderTip ?? this.riderTip,
      selectedDeliverySlot: selectedDeliverySlot ?? this.selectedDeliverySlot,
      kitchenNote: kitchenNote ?? this.kitchenNote,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void addItem(
    MenuItem menuItem, {
    int quantity = 1,
    List<CustomizationOption> selectedOptions = const [],
    String kitchenNote = '',
  }) {
    final optionIds = selectedOptions.map((o) => o.id).toList()..sort();
    final signature = '${menuItem.id}|${optionIds.join(",")}|${kitchenNote.trim()}';

    final existingIndex = state.items.indexWhere((i) => i.id == signature);
    if (existingIndex != -1) {
      final updated = [...state.items];
      final current = updated[existingIndex];
      updated[existingIndex] = current.copyWith(quantity: current.quantity + quantity);
      state = state.copyWith(items: updated);
    } else {
      final defaults = selectedOptions.isNotEmpty
          ? selectedOptions
          : menuItem.customizationGroups
              .where((g) => g.isRequired)
              .expand((g) => g.options.where((o) => o.isDefault))
              .toList();
      final defaultKey = defaults.map((o) => o.id).toList()..sort();
      final finalId = '${menuItem.id}|${defaultKey.join(",")}|${kitchenNote.trim()}';
      final matchAfterDefault = state.items.indexWhere((i) => i.id == finalId);
      if (matchAfterDefault != -1) {
        final updated = [...state.items];
        final current = updated[matchAfterDefault];
        updated[matchAfterDefault] =
            current.copyWith(quantity: current.quantity + quantity);
        state = state.copyWith(items: updated);
      } else {
        state = state.copyWith(
          items: [
            ...state.items,
            CartItem(
              id: finalId,
              menuItem: menuItem,
              quantity: quantity,
              selectedOptions: defaults,
              kitchenNote: kitchenNote.trim(),
            ),
          ],
        );
      }
    }
  }

  void incrementItem(String cartItemId) {
    final updated = state.items.map((item) {
      if (item.id == cartItemId) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();
    state = state.copyWith(items: updated);
  }

  void decrementItem(String cartItemId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.id == cartItemId) {
        if (item.quantity > 1) {
          updated.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        updated.add(item);
      }
    }
    final nextSubtotal = updated.fold<double>(0, (s, i) => s + i.totalPrice);
    final clearCoupon = state.appliedCoupon != null &&
        nextSubtotal < state.appliedCoupon!.minOrderValue;
    state = state.copyWith(items: updated, clearCoupon: clearCoupon);
  }

  void decrementDish(String menuItemId) {
    final idx = state.items.lastIndexWhere((i) => i.menuItem.id == menuItemId);
    if (idx != -1) {
      decrementItem(state.items[idx].id);
    }
  }

  void applyCoupon(Coupon coupon) {
    state = state.copyWith(appliedCoupon: coupon);
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true);
  }

  void toggleCutlery(bool value) {
    state = state.copyWith(cutleryRequested: value);
  }

  void selectTip(int tipAmount) {
    state = state.copyWith(riderTip: tipAmount);
  }

  void selectDeliverySlot(String slot) {
    state = state.copyWith(selectedDeliverySlot: slot);
  }

  void clearCart() {
    state = const CartState();
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(CartNotifier.new);
