import '../../domain/models/delivery.dart';
import '../../domain/models/order.dart';

/// Modular delivery tracking interface.
/// Supports BOTH internal delivery fleet AND third-party delivery services
/// with zero changes to UI widgets.
abstract interface class DeliveryTrackingService {
  DeliveryTrackingSnapshot buildSnapshot(
    KitchenOrder order, {
    DeliveryMode? overrideMode,
  });
}

class MockDeliveryTrackingService implements DeliveryTrackingService {
  const MockDeliveryTrackingService();

  static const _kitchen = DeliveryGeoPoint(latitude: 12.9784, longitude: 77.6408);
  static const _customer = DeliveryGeoPoint(latitude: 12.9662, longitude: 77.6295);

  @override
  DeliveryTrackingSnapshot buildSnapshot(
    KitchenOrder order, {
    DeliveryMode? overrideMode,
  }) {
    final mode = overrideMode ?? DeliveryMode.internalFleet;
    final progress = switch (order.status) {
      OrderStatus.confirmed => 0.08,
      OrderStatus.preparing => 0.22,
      OrderStatus.packed => 0.36,
      OrderStatus.outForDelivery => 0.72,
      OrderStatus.delivered => 1.0,
    };

    final lat = _kitchen.latitude +
        (_customer.latitude - _kitchen.latitude) * progress;
    final lng = _kitchen.longitude +
        (_customer.longitude - _kitchen.longitude) * progress;

    final partner = mode == DeliveryMode.internalFleet
        ? DeliveryPartnerInfo(
            id: 'dp-int-042',
            name: order.riderName ?? 'Karthik Gowda',
            mode: DeliveryMode.internalFleet,
            phone: order.riderPhone ?? '+91 98801 44120',
            vehicleInfo: 'KA-01-EV-4820 · Electric Scooter',
            rating: 4.9,
          )
        : DeliveryPartnerInfo(
            id: 'dp-3p-918',
            name: 'Express Fleet Partner',
            mode: DeliveryMode.thirdPartyProvider,
            phone: '+91 80000 12345',
            providerName: 'Third-Party Logistics (Configurable)',
            externalTrackingId: 'TRK-${order.orderNumber}',
          );

    return DeliveryTrackingSnapshot(
      orderId: order.id,
      mode: mode,
      progress: progress,
      etaLabel: order.estimatedArrival,
      kitchenLocation: _kitchen,
      customerLocation: _customer,
      partnerLocation: DeliveryGeoPoint(latitude: lat, longitude: lng),
      isSimulated: true,
      partner: partner,
    );
  }
}
