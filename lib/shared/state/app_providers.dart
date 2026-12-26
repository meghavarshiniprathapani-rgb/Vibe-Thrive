import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/services/delivery_tracking_service.dart';
import '../../core/services/location_service.dart';
import '../../core/services/payment_gateway_service.dart';
import '../../data/mock/mock_kitchen_repository.dart';
import '../../data/repositories/kitchen_repository.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/models/menu_item.dart';

/// Replace with remote config fetched from your backend in production.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.mock);

/// Swap this single provider override when connecting to a live REST/Firebase backend.
final kitchenRepositoryProvider = Provider<KitchenRepository>((ref) {
  return const MockKitchenRepository();
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return const MockLocationService();
});

final paymentGatewayServiceProvider = Provider<PaymentGatewayService>((ref) {
  return const MockPaymentGatewayService();
});

final deliveryTrackingServiceProvider =
    Provider<DeliveryTrackingService>((ref) {
  return const MockDeliveryTrackingService();
});

final menuItemsProvider = Provider<List<MenuItem>>((ref) {
  return ref.watch(kitchenRepositoryProvider).getMenuItems();
});

final promoBannersProvider = Provider<List<PromoBanner>>((ref) {
  return ref.watch(kitchenRepositoryProvider).getPromoBanners();
});

final availableCouponsProvider = Provider<List<Coupon>>((ref) {
  return ref.watch(kitchenRepositoryProvider).getAvailableCoupons();
});

class SplashCompletedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markCompleted() => state = true;

  void reset() => state = false;
}

/// Resets to false on every cold start, restart, hot restart, or web reload
/// so the animated brand splash video always plays first.
final splashCompletedProvider = NotifierProvider<SplashCompletedNotifier, bool>(
  SplashCompletedNotifier.new,
);

class AuthSessionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void signIn() => state = true;

  void signOut() => state = false;
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, bool>(
  AuthSessionNotifier.new,
);

class LocationConfiguredNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markConfigured() => state = true;
}

final locationConfiguredProvider =
    NotifierProvider<LocationConfiguredNotifier, bool>(
  LocationConfiguredNotifier.new,
);

class SelectedDietaryFilterNotifier extends Notifier<DietaryTag?> {
  @override
  DietaryTag? build() => null;

  void select(DietaryTag? tag) {
    state = state == tag ? null : tag;
  }

  void clear() => state = null;
}

final selectedDietaryFilterProvider =
    NotifierProvider<SelectedDietaryFilterNotifier, DietaryTag?>(
  SelectedDietaryFilterNotifier.new,
);
