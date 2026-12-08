import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/menu_item.dart';
import '../../services/shop_service.dart';
import '../service_providers.dart';

class OwnerMenuController extends StateNotifier<AsyncValue<List<MenuItem>>> {
  OwnerMenuController(this._service, this._shopId) : super(const AsyncValue.loading()) {
    _load();
  }

  final ShopService _service;
  final String _shopId;

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.fetchMenu(_shopId));
  }

  Future<void> addItem(MenuItem item) async {
    await _service.addMenuItem(item);
    await _load();
  }

  Future<void> updateItem(MenuItem item) async {
    await _service.updateMenuItem(item);
    await _load();
  }

  Future<void> deleteItem(String itemId) async {
    await _service.deleteMenuItem(shopId: _shopId, itemId: itemId);
    await _load();
  }

  Future<void> toggleAvailability(MenuItem item) => updateItem(_toggled(item));

  MenuItem _toggled(MenuItem item) => MenuItem(
        id: item.id,
        shopId: item.shopId,
        name: item.name,
        description: item.description,
        imageUrl: item.imageUrl,
        pricePerUnit: item.pricePerUnit,
        unit: item.unit,
        category: item.category,
        isAvailable: !item.isAvailable,
        isFeatured: item.isFeatured,
        isFresh: item.isFresh,
        cutOptions: item.cutOptions,
      );
}

final ownerMenuControllerProvider =
    StateNotifierProvider.family<OwnerMenuController, AsyncValue<List<MenuItem>>, String>((ref, shopId) {
  return OwnerMenuController(ref.watch(shopServiceProvider), shopId);
});
