import 'dart:math';
import '../core/constants/app_constants.dart';
import '../data/mock/mock_data.dart';
import '../models/menu_item.dart';
import '../models/shop.dart';
import 'location_service.dart';

/// Abstraction over "wherever shop data comes from". [MockShopService]
/// simulates network latency and server-side availability flicker so the UI
/// has something realistic to render. Swap this for a Dio-backed
/// implementation hitting real endpoints (see README "API contract").
abstract class ShopService {
  Future<List<Shop>> fetchNearbyShops({
    required double lat,
    required double lng,
  });
  Future<Shop> fetchShopDetail(String shopId);
  Future<List<MenuItem>> fetchMenu(String shopId);

  // --- Admin-panel seam: shop owners manage their own listing/menu here. ---
  Future<Shop> updateShop(Shop shop);
  Future<MenuItem> addMenuItem(MenuItem item);
  Future<MenuItem> updateMenuItem(MenuItem item);
  Future<void> deleteMenuItem({required String shopId, required String itemId});

  // --- Staff admin portal seam: the full unfiltered directory, no
  // distance calc or availability flicker (those are customer-facing only).
  List<Shop> get allShops;

  /// Staff-only: permanently removes a shop (and its menu) from the
  /// platform. Distinct from suspension, which is reversible.
  Future<void> deleteShop(String shopId);
}

class MockShopService implements ShopService {
  MockShopService({LocationService? locationService})
    : _locationService = locationService ?? LocationService();

  final LocationService _locationService;
  final _random = Random();

  // Mutable in-memory copies so owner edits (via the admin panel) are
  // immediately visible to the customer-facing screens too, the same way a
  // real backend would persist a write for every reader. Seeded once from
  // MockData; a real ShopService just talks to the server instead.
  final List<Shop> _shops = List.of(MockData.shops);
  final Map<String, List<MenuItem>> _menu = {
    for (final entry in MockData.menuByShopId.entries)
      entry.key: List.of(entry.value),
  };

  @override
  Future<List<Shop>> fetchNearbyShops({
    required double lat,
    required double lng,
  }) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    return _shops.map((shop) {
      final distance = _locationService.distanceKm(
        lat,
        lng,
        shop.lat,
        shop.lng,
      );
      // Small deterministic-ish availability flicker to simulate a live feed.
      final flicker = _random.nextDouble() > 0.92
          ? !shop.isAvailable
          : shop.isAvailable;
      return shop.copyWith(
        distanceKm: distance,
        isAvailable: shop.isOpenNow && flicker,
      );
    }).toList();
  }

  @override
  Future<Shop> fetchShopDetail(String shopId) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    return _shops.firstWhere((s) => s.id == shopId, orElse: () => _shops.first);
  }

  @override
  Future<List<MenuItem>> fetchMenu(String shopId) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    return _menu[shopId] ?? const [];
  }

  @override
  Future<Shop> updateShop(Shop shop) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    final index = _shops.indexWhere((s) => s.id == shop.id);
    if (index != -1) _shops[index] = shop;
    return shop;
  }

  @override
  Future<MenuItem> addMenuItem(MenuItem item) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    _menu.putIfAbsent(item.shopId, () => []).add(item);
    return item;
  }

  @override
  Future<MenuItem> updateMenuItem(MenuItem item) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    final items = _menu[item.shopId];
    if (items != null) {
      final index = items.indexWhere((m) => m.id == item.id);
      if (index != -1) items[index] = item;
    }
    return item;
  }

  @override
  Future<void> deleteMenuItem({
    required String shopId,
    required String itemId,
  }) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    _menu[shopId]?.removeWhere((m) => m.id == itemId);
  }

  @override
  List<Shop> get allShops => List.unmodifiable(_shops);

  @override
  Future<void> deleteShop(String shopId) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    _shops.removeWhere((s) => s.id == shopId);
    _menu.remove(shopId);
  }
}
