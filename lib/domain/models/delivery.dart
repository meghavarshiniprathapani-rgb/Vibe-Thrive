enum DeliveryMode {
  internalFleet('Internal Delivery Fleet'),
  thirdPartyProvider('Third-Party Delivery Partner');

  const DeliveryMode(this.label);
  final String label;
}

class DeliveryGeoPoint {
  const DeliveryGeoPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class DeliveryPartnerInfo {
  const DeliveryPartnerInfo({
    required this.id,
    required this.name,
    required this.mode,
    this.phone,
    this.vehicleInfo,
    this.rating,
    this.providerName,
    this.externalTrackingId,
  });

  final String id;
  final String name;
  final DeliveryMode mode;
  final String? phone;
  final String? vehicleInfo;
  final double? rating;
  final String? providerName;
  final String? externalTrackingId;
}

class DeliveryTrackingSnapshot {
  const DeliveryTrackingSnapshot({
    required this.orderId,
    required this.mode,
    required this.progress,
    required this.etaLabel,
    required this.kitchenLocation,
    required this.customerLocation,
    required this.partnerLocation,
    required this.isSimulated,
    this.partner,
  });

  final String orderId;
  final DeliveryMode mode;
  /// Normalized route progress between 0.0 (at kitchen) and 1.0 (delivered).
  final double progress;
  final String etaLabel;
  final DeliveryGeoPoint kitchenLocation;
  final DeliveryGeoPoint customerLocation;
  final DeliveryGeoPoint partnerLocation;
  final bool isSimulated;
  final DeliveryPartnerInfo? partner;
}
