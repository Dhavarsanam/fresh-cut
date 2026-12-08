import 'package:geolocator/geolocator.dart';

enum LocationPermissionResult { granted, deniedOnce, deniedForever, serviceDisabled }

/// Thin wrapper around geolocator so the rest of the app depends on an
/// interface, not a plugin directly (easier to mock in tests).
class LocationService {
  /// Reference point used when running in a simulator with no real GPS fix
  /// and permission has not been resolved yet (Bengaluru, MG Road).
  static const fallbackLat = 12.9716;
  static const fallbackLng = 77.5946;

  Future<LocationPermissionResult> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationPermissionResult.serviceDisabled;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationPermissionResult.deniedForever;
    }
    if (permission == LocationPermission.denied) {
      return LocationPermissionResult.deniedOnce;
    }
    return LocationPermissionResult.granted;
  }

  Future<Position> getCurrentPosition() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000;
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
