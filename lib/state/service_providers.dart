import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/admin_auth_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/order_service.dart';
import '../services/shop_service.dart';
import '../services/storage/cart_storage.dart';
import '../services/storage/prefs_service.dart';

/// Service providers are the single seam between the app and "the backend".
/// Swap the Mock* implementations for real API-backed classes without
/// touching any widget or controller.
final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
final shopServiceProvider = Provider<ShopService>((ref) => MockShopService());
final authServiceProvider = Provider<AuthService>((ref) => MockAuthService());
final adminAuthServiceProvider = Provider<AdminAuthService>((ref) => MockAdminAuthService());
final orderServiceProvider = Provider<OrderService>((ref) => MockOrderService());
final cartStorageProvider = Provider<CartStorage>((ref) => CartStorage());

/// Overridden in main() with a fully-initialized instance before runApp,
/// since SharedPreferences loading is async and providers must be sync here.
final prefsServiceProvider = Provider<PrefsService>((ref) {
  throw UnimplementedError('prefsServiceProvider must be overridden in main()');
});