import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibe_thrive/app.dart';
import 'package:vibe_thrive/core/services/delivery_tracking_service.dart';
import 'package:vibe_thrive/core/services/payment_gateway_service.dart';
import 'package:vibe_thrive/data/mock/mock_kitchen_repository.dart';
import 'package:vibe_thrive/domain/models/delivery.dart';
import 'package:vibe_thrive/domain/models/menu_item.dart';
import 'package:vibe_thrive/domain/models/payment.dart';
import 'package:vibe_thrive/domain/models/subscription.dart';
import 'package:vibe_thrive/shared/state/cart_notifier.dart';

void main() {
  group('Vibe&Thrive Domain, Services & Pricing', () {
    const repo = MockKitchenRepository();

    test('All 8 required food categories contain menu items', () {
      final items = repo.getMenuItems();
      expect(MenuCategory.values.length, 8);
      for (final category in MenuCategory.values) {
        expect(
          items.any((item) => item.category == category),
          isTrue,
          reason: 'Missing menu item for ${category.label}',
        );
      }
    });

    test('Daily, Weekly and Monthly subscription quotes compute properly', () {
      final daily = repo.calculateSubscriptionQuote(
        goal: SubscriptionGoal.balanced,
        duration: PlanDuration.daily,
        slotPreference: MealSlotPreference.lunch,
        isVegOnly: true,
      );
      final weekly = repo.calculateSubscriptionQuote(
        goal: SubscriptionGoal.balanced,
        duration: PlanDuration.weekly,
        slotPreference: MealSlotPreference.lunch,
        isVegOnly: true,
      );
      final monthly = repo.calculateSubscriptionQuote(
        goal: SubscriptionGoal.balanced,
        duration: PlanDuration.monthly,
        slotPreference: MealSlotPreference.lunch,
        isVegOnly: true,
      );

      expect(daily.totalMeals, 1);
      expect(weekly.totalMeals, 7);
      expect(monthly.totalMeals, 30);
      expect(
        monthly.discountedPricePerMeal,
        lessThanOrEqualTo(weekly.discountedPricePerMeal),
      );
      expect(
        weekly.discountedPricePerMeal,
        lessThanOrEqualTo(daily.discountedPricePerMeal),
      );
    });

    test('Cart calculates GST, free delivery threshold, and coupon discount', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final menu = repo.getMenuItems();
      final coupon =
          repo.getAvailableCoupons().firstWhere((c) => c.code == 'VIBE15');
      final notifier = container.read(cartProvider.notifier);

      notifier.addItem(menu.first, quantity: 2); // 2 * 349 = 698
      notifier.applyCoupon(coupon);

      final bill = container.read(cartProvider).billSummary;
      expect(bill.itemSubtotal, 698);
      expect(bill.deliveryFee, 0);
      expect(bill.discount, closeTo(104.7, 0.01));
      expect(bill.gst, greaterThan(0));
      expect(bill.grandTotal, greaterThan(500));
    });

    test('Delivery tracking service supports internal and third-party modes', () {
      const tracker = MockDeliveryTrackingService();
      final order = repo.getInitialOrders().first;

      final internal = tracker.buildSnapshot(
        order,
        overrideMode: DeliveryMode.internalFleet,
      );
      final thirdParty = tracker.buildSnapshot(
        order,
        overrideMode: DeliveryMode.thirdPartyProvider,
      );

      expect(internal.mode, DeliveryMode.internalFleet);
      expect(thirdParty.mode, DeliveryMode.thirdPartyProvider);
      expect(thirdParty.partner?.externalTrackingId, isNotEmpty);
    });

    test('Mock payment gateway supports success and failure states', () async {
      const gateway = MockPaymentGatewayService();
      final ok = await gateway.processPayment(
        const PaymentIntent(
          orderReference: 'VT-1',
          amount: 299,
          currencySymbol: '₹',
          methodId: 'pm-upi',
          methodTitle: 'UPI',
          methodType: 'upi',
        ),
      );
      final fail = await gateway.processPayment(
        const PaymentIntent(
          orderReference: 'VT-2',
          amount: 299,
          currencySymbol: '₹',
          methodId: 'pm-upi',
          methodTitle: 'UPI',
          methodType: 'upi',
          simulateFailure: true,
        ),
      );

      expect(ok.isSuccess, isTrue);
      expect(fail.isSuccess, isFalse);
    });
  });

  group('Vibe&Thrive App Widget Flow', () {
    testWidgets(
      'Splash -> Login OTP banner -> Location -> 2-page Home -> Tabs',
      (tester) async {
        tester.view.physicalSize = const Size(412 * 3, 915 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: VibeThriveApp(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Verify 10-second splash auto-transitions cleanly (no Skip button)
        expect(find.text('Skip'), findsNothing);
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();

        // Login & Signup tabs visible
        expect(find.text('Log In'), findsOneWidget);
        expect(find.text('Sign Up'), findsOneWidget);

        // Send OTP -> on-screen OTP notification banner appears
        await tester.tap(find.text('Send OTP'));
        await tester.pumpAndSettle();
        expect(find.text('Vibe&Thrive · OTP Notification'), findsOneWidget);

        // Tap notification to autofill, then verify & log in
        await tester.tap(find.text('Vibe&Thrive · OTP Notification'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Verify & Log In'));
        await tester.pumpAndSettle();

        // Location permission screen -> Allow Location
        expect(find.text('Where should we deliver?'), findsOneWidget);
        await tester.tap(find.text('Allow Location Access'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Home Page 1: Orders with exact 8 food categories
        expect(find.text('Explore 8 Food Categories'), findsOneWidget);
        expect(find.text('Healthy Bowls'), findsWidgets);
        expect(find.text('Soups & Salads'), findsWidgets);
        expect(find.text('Snacks & Chaats'), findsWidgets);
        expect(find.text('Desserts'), findsWidgets);

        // Home Page 2: Subscription Plans (Daily, Weekly, Monthly)
        await tester.tap(find.text('Subscription Plans'));
        await tester.pumpAndSettle();
        expect(find.text('Daily'), findsWidgets);
        expect(find.text('Weekly'), findsWidgets);
        expect(find.text('Monthly'), findsWidgets);

        // Bottom navigation tabs
        await tester.tap(find.text('Orders').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Account'));
        await tester.pumpAndSettle();
        expect(find.text('Ananya Rao'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );
  });
}
