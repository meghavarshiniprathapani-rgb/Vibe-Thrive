enum LocationPermissionState {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
}

class DetectedLocation {
  const DetectedLocation({
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    required this.area,
  });

  final double latitude;
  final double longitude;
  final String formattedAddress;
  final String area;
}

/// Location permission & GPS abstraction.
/// Plug in `geolocator` + `geocoding` when ready without changing UI code.
abstract interface class LocationService {
  Future<LocationPermissionState> requestPermission();
  Future<DetectedLocation> getCurrentLocation();
}

class MockLocationService implements LocationService {
  const MockLocationService();

  @override
  Future<LocationPermissionState> requestPermission() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return LocationPermissionState.granted;
  }

  @override
  Future<DetectedLocation> getCurrentLocation() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return const DetectedLocation(
      latitude: 12.9716,
      longitude: 77.6412,
      formattedAddress: '42, 12th Main Road, HAL 2nd Stage',
      area: 'Indiranagar (Sample GPS)',
    );
  }
}
