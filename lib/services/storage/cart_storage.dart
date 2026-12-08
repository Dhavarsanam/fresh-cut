import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../models/cart_item.dart';

/// Persists the cart as a list of plain maps in a Hive box, so it survives
/// app restarts and works fully offline. No generated TypeAdapter is needed
/// since we only store JSON-safe primitives.
class CartStorage {
  Box get _box => Hive.box(AppConstants.hiveCartBox);

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.hiveCartBox);
  }

  List<CartItem> load() {
    final raw = _box.get(AppConstants.hiveCartKey) as List?;
    if (raw == null) return [];
    return raw
        .cast<Map>()
        .map((m) => CartItem.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> save(List<CartItem> items) async {
    await _box.put(AppConstants.hiveCartKey, items.map((e) => e.toJson()).toList());
  }

  Future<void> clear() async {
    await _box.delete(AppConstants.hiveCartKey);
  }
}
