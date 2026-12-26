import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/payment.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/order_notifier.dart';
import '../../shared/state/profile_notifier.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _processing = false;
  bool _simulateFailure = false;
  String? _errorMessage;

  Future<void> _payNow() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      context.go('/home');
      return;
    }
    final profile = ref.read(profileProvider);
    final method = profile.defaultPaymentMethod;
    final config = ref.read(appConfigProvider);
    final bill = cart.billSummary;

    setState(() {
      _processing = true;
      _errorMessage = null;
    });

    final result =
        await ref.read(paymentGatewayServiceProvider).processPayment(
              PaymentIntent(
                orderReference: 'VT-${DateTime.now().millisecondsSinceEpoch}',
                amount: bill.grandTotal,
                currencySymbol: config.currencySymbol,
                methodId: method.id,
                methodTitle: method.title,
                methodType: method.type,
                simulateFailure: _simulateFailure,
              ),
            );

    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() {
        _processing = false;
        _errorMessage = result.message ?? 'Payment failed. Please try again.';
      });
      return;
    }

    final order = ref.read(ordersProvider.notifier).placeOrder(
          cart: cart,
          addressLabel: profile.defaultAddress.shortSummary,
          paymentMethod: method.title,
        );
    final points = (order.totalAmount / 25).round().clamp(5, 100);
    ref.read(profileProvider.notifier).earnPoints(points);
    ref.read(cartProvider.notifier).clearCart();

    context.go('/order-confirmed/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final profile = ref.watch(profileProvider);
    final bill = cart.billSummary;

    return Scaffold(
      appBar: AppBar(title: const Text('Select Payment Mode')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AMOUNT PAYABLE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppFormatters.inr(bill.grandTotal, showDecimals: true),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${cart.totalQuantity} item(s)',
                  style: const TextStyle(
                    color: AppColors.terracottaLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Payment Gateway Options',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final method in profile.paymentMethods)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color:
                        method.isDefault ? AppColors.forest : AppColors.border,
                    width: method.isDefault ? 1.6 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: _processing
                      ? null
                      : () => ref
                          .read(profileProvider.notifier)
                          .setDefaultPaymentMethod(method.id),
                  leading: Icon(
                    switch (method.type) {
                      'upi' => Icons.account_balance_rounded,
                      'card' => Icons.credit_card_rounded,
                      'wallet' => Icons.account_balance_wallet_outlined,
                      'netbanking' => Icons.language_rounded,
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
          const SizedBox(height: 8),
          Material(
            color: AppColors.warningBg,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: SwitchListTile(
              title: const Text(
                'Simulate Payment Failure (Test Retry)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              subtitle: const Text(
                'Demo toggle to preview gateway error handling',
                style: TextStyle(fontSize: 11.5),
              ),
              activeThumbColor: AppColors.warning,
              value: _simulateFailure,
              onChanged:
                  _processing ? null : (v) => setState(() => _simulateFailure = v),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.terracottaMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.nonVeg),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.nonVeg,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.nonVeg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _processing ? null : _payNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: _processing
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text('Processing via Gateway...'),
                    ],
                  )
                : Text(
                    _errorMessage != null
                        ? 'Retry Payment · ${AppFormatters.inr(bill.grandTotal)}'
                        : 'Pay ${AppFormatters.inr(bill.grandTotal, showDecimals: true)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ),
    );
  }
}
