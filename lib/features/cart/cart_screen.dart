import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/cart_item.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/profile_notifier.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/veg_badge.dart';
import 'address_sheet.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  void _showCouponSheet(BuildContext context, WidgetRef ref, double subtotal) {
    final coupons = ref.read(availableCouponsProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cream,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              'Available Offers',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (final Coupon coupon in coupons) ...[
              Builder(
                builder: (_) {
                  final eligible = subtotal >= coupon.minOrderValue;
                  final missing = coupon.minOrderValue - subtotal;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: eligible ? AppColors.forestMuted : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.terracottaMuted,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  coupon.code,
                                  style: const TextStyle(
                                    color: AppColors.terracotta,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                coupon.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                eligible
                                    ? coupon.description
                                    : 'Add ${AppFormatters.inr(missing)} more to unlock',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: eligible
                                      ? AppColors.inkSecondary
                                      : AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: eligible
                              ? () {
                                  ref
                                      .read(cartProvider.notifier)
                                      .applyCoupon(coupon);
                                  Navigator.of(ctx).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('Coupon ${coupon.code} applied!'),
                                    ),
                                  );
                                }
                              : null,
                          child: const Text(
                            'APPLY',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showPaymentSheet(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cream,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              'Choose Payment Method',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (final method in profile.paymentMethods)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppColors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: method.isDefault
                          ? AppColors.forest
                          : AppColors.border,
                      width: method.isDefault ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                  onTap: () {
                    ref
                        .read(profileProvider.notifier)
                        .setDefaultPaymentMethod(method.id);
                    Navigator.of(ctx).pop();
                  },
                  leading: Icon(
                    switch (method.type) {
                      'upi' => Icons.account_balance_rounded,
                      'card' => Icons.credit_card_rounded,
                      'wallet' => Icons.account_balance_wallet_outlined,
                      _ => Icons.payments_outlined,
                    },
                    color: AppColors.forest,
                  ),
                  title: Text(
                    method.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    method.subtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Icon(
                    method.isDefault
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: method.isDefault
                        ? AppColors.forest
                        : AppColors.inkTertiary,
                  ),
                ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;
    context.push('/payment');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final profile = ref.watch(profileProvider);
    final bill = cart.billSummary;

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Cart')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: const BoxDecoration(
                    color: AppColors.oat,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 38,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your cart is empty',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Explore fresh bowls, wraps & homestyle thalis prepared daily in our kitchen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Browse Menu'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final remainingForFreeDelivery =
        (AppConstants.freeDeliveryThreshold - cart.subtotal).clamp(0, 9999);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart (${cart.totalQuantity})'),
        actions: [
          TextButton(
            onPressed: () => ref.read(cartProvider.notifier).clearCart(),
            child: const Text(
              'Clear',
              style: TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          // Free delivery progress bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: remainingForFreeDelivery == 0
                  ? AppColors.successBg
                  : AppColors.forestMuted,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  remainingForFreeDelivery == 0
                      ? Icons.check_circle_rounded
                      : Icons.local_shipping_outlined,
                  color: AppColors.forest,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    remainingForFreeDelivery == 0
                        ? 'You unlocked FREE delivery on this order!'
                        : 'Add ${AppFormatters.inr(remainingForFreeDelivery)} more for FREE delivery',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Cart Items
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < cart.items.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 14, endIndent: 14),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FoodImage(
                          assetPath: cart.items[i].menuItem.imageAsset,
                          width: 60,
                          height: 60,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  VegBadge(
                                    isVeg: cart.items[i].menuItem.isVeg,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      cart.items[i].menuItem.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (cart.items[i].customizationSummary.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    cart.items[i].customizationSummary,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.inkSecondary,
                                    ),
                                  ),
                                ),
                              if (cart.items[i].kitchenNote.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    'Note: ${cart.items[i].kitchenNote}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.terracotta,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppFormatters.inr(cart.items[i].totalPrice),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  QuantityStepper(
                                    quantity: cart.items[i].quantity,
                                    compact: true,
                                    onAdd: () => ref
                                        .read(cartProvider.notifier)
                                        .incrementItem(cart.items[i].id),
                                    onRemove: () => ref
                                        .read(cartProvider.notifier)
                                        .decrementItem(cart.items[i].id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Coupon Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_offer_outlined,
                  color: AppColors.terracotta,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cart.appliedCoupon != null
                            ? '${cart.appliedCoupon!.code} applied'
                            : 'Apply Coupon Code',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        cart.appliedCoupon != null
                            ? 'Saving ${AppFormatters.inr(bill.discount, showDecimals: true)}'
                            : 'Try VIBE15 or THRIVE100',
                        style: TextStyle(
                          fontSize: 12,
                          color: cart.appliedCoupon != null
                              ? AppColors.success
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: cart.appliedCoupon != null
                      ? () => ref.read(cartProvider.notifier).removeCoupon()
                      : () => _showCouponSheet(context, ref, cart.subtotal),
                  child: Text(
                    cart.appliedCoupon != null ? 'Remove' : 'View Offers',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.terracotta,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Delivery Slot & Address
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 19,
                      color: AppColors.forest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deliver to ${profile.defaultAddress.label}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '${profile.defaultAddress.addressLine}, ${profile.defaultAddress.area}',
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
                    TextButton(
                      onPressed: () => showAddressSheet(context),
                      child: const Text('Change'),
                    ),
                  ],
                ),
                const Divider(height: 18),
                const Text(
                  'Delivery Window',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.deliverySlots.map((slot) {
                    final selected = cart.selectedDeliverySlot == slot;
                    return ChoiceChip(
                      label: Text(
                        slot,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: selected,
                      onSelected: (_) => ref
                          .read(cartProvider.notifier)
                          .selectDeliverySlot(slot),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Cutlery & Rider Tip
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Include eco-friendly cutlery',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'Help us reduce waste by keeping this off',
                    style: TextStyle(fontSize: 12),
                  ),
                  activeThumbColor: AppColors.forest,
                  value: cart.cutleryRequested,
                  onChanged: (v) =>
                      ref.read(cartProvider.notifier).toggleCutlery(v),
                ),
                const Divider(height: 12),
                const Text(
                  'Tip your delivery partner',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: AppConstants.tipOptions.map((tip) {
                    final selected = cart.riderTip == tip;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tip == 0 ? 'None' : '₹$tip'),
                        selected: selected,
                        onSelected: (_) =>
                            ref.read(cartProvider.notifier).selectTip(tip),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 14),
          // Bill Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bill Summary',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 12),
                _BillRow(
                  label: 'Item Subtotal',
                  value: AppFormatters.inr(bill.itemSubtotal, showDecimals: true),
                ),
                _BillRow(
                  label: 'Eco Packaging',
                  value: AppFormatters.inr(bill.packagingFee, showDecimals: true),
                ),
                _BillRow(
                  label: 'Delivery Fee',
                  value: bill.deliveryFee == 0
                      ? 'FREE'
                      : AppFormatters.inr(bill.deliveryFee, showDecimals: true),
                  valueColor: bill.deliveryFee == 0 ? AppColors.success : null,
                ),
                if (bill.discount > 0)
                  _BillRow(
                    label: 'Coupon Discount',
                    value:
                        '-${AppFormatters.inr(bill.discount, showDecimals: true)}',
                    valueColor: AppColors.success,
                  ),
                _BillRow(
                  label: 'GST (5%)',
                  value: AppFormatters.inr(bill.gst, showDecimals: true),
                ),
                if (bill.riderTip > 0)
                  _BillRow(
                    label: 'Rider Tip',
                    value: AppFormatters.inr(bill.riderTip, showDecimals: true),
                  ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'To Pay',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      AppFormatters.inr(bill.grandTotal, showDecimals: true),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: AppColors.forest,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.paddingOf(context).bottom + 12,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _showPaymentSheet(context, ref),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'PAY USING',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.inkTertiary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 16,
                          color: AppColors.inkTertiary,
                        ),
                      ],
                    ),
                    Text(
                      profile.defaultPaymentMethod.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () => _placeOrder(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
              ),
              child: Text(
                'Continue to Pay · ${AppFormatters.inr(bill.grandTotal)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.inkSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
