import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/shop.dart';
import '../../services/shop_service.dart';
import '../service_providers.dart';

/// Staff admin portal — the full, unfiltered shop directory (no distance
/// calc/availability flicker, unlike the customer-facing nearby list), plus
/// the one moderation action staff have: suspending/reactivating a shop.
class AdminShopsController extends StateNotifier<List<Shop>> {
  AdminShopsController(this._service) : super(const []) {
    refresh();
  }

  final ShopService _service;

  void refresh() => state = _service.allShops;

  Future<void> setSuspended(Shop shop, bool isSuspended) async {
    await _service.updateShop(shop.copyWith(isSuspended: isSuspended));
    refresh();
  }

  /// Full profile edit from the admin panel (name, address, hours, etc.) —
  /// distinct from the narrower [setSuspended] moderation toggle.
  Future<void> update(Shop shop) async {
    await _service.updateShop(shop);
    refresh();
  }

  Future<void> delete(String shopId) async {
    await _service.deleteShop(shopId);
    refresh();
  }
}

final adminShopsControllerProvider =
    StateNotifierProvider<AdminShopsController, List<Shop>>((ref) {
      return AdminShopsController(ref.watch(shopServiceProvider));
    });
