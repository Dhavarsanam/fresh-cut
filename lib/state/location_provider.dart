import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/location_service.dart';
import 'service_providers.dart';

sealed class LocationState {
  const LocationState();
}

class LocationInitial extends LocationState {
  const LocationInitial();
}

class LocationLoading extends LocationState {
  const LocationLoading();
}

class LocationGranted extends LocationState {
  const LocationGranted(this.lat, this.lng);
  final double lat;
  final double lng;
}

class LocationDenied extends LocationState {
  const LocationDenied(this.canRetry);
  final bool canRetry;
}

class LocationServiceOff extends LocationState {
  const LocationServiceOff();
}

class LocationController extends StateNotifier<LocationState> {
  LocationController(this._service) : super(const LocationInitial());

  final LocationService _service;

  Future<void> resolve() async {
    state = const LocationLoading();
    final permission = await _service.ensurePermission();
    switch (permission) {
      case LocationPermissionResult.granted:
        try {
          final pos = await _service.getCurrentPosition();
          state = LocationGranted(pos.latitude, pos.longitude);
        } catch (_) {
          // Fall back to a reference point so search still works in the sim.
          state = const LocationGranted(LocationService.fallbackLat, LocationService.fallbackLng);
        }
      case LocationPermissionResult.deniedOnce:
        state = const LocationDenied(true);
      case LocationPermissionResult.deniedForever:
        state = const LocationDenied(false);
      case LocationPermissionResult.serviceDisabled:
        state = const LocationServiceOff();
    }
  }

  /// Lets the user continue browsing with an approximate location instead
  /// of blocking the whole app behind a permission prompt.
  void useApproximateLocation() {
    state = const LocationGranted(LocationService.fallbackLat, LocationService.fallbackLng);
  }
}

final locationControllerProvider = StateNotifierProvider<LocationController, LocationState>((ref) {
  return LocationController(ref.watch(locationServiceProvider));
});
