import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/shop.dart';
import '../../services/shop_service.dart';
import '../auth_provider.dart';
import '../service_providers.dart';

/// The shop the signed-in owner manages, or null for a customer account.
final ownerShopIdProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider).user?.ownerShopId;
});

class OwnerShopController extends StateNotifier<AsyncValue<Shop>> {
  OwnerShopController(this._service, this._shopId) : super(const AsyncValue.loading()) {
    _load();
  }

  final ShopService _service;
  final String _shopId;

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.fetchShopDetail(_shopId));
  }

  Future<void> save(Shop updated) async {
    state = await AsyncValue.guard(() => _service.updateShop(updated));
  }

  Future<void> toggleOpen(bool isOpenNow) async {
    final current = state.value;
    if (current == null) return;
    await save(current.copyWith(isOpenNow: isOpenNow));
  }
}

final ownerShopControllerProvider =
    StateNotifierProvider.family<OwnerShopController, AsyncValue<Shop>, String>((ref, shopId) {
  return OwnerShopController(ref.watch(shopServiceProvider), shopId);
});
