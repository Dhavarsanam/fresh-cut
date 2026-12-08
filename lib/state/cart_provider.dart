import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../services/storage/cart_storage.dart';
import 'service_providers.dart';

class CartState {
  const CartState({this.items = const [], this.shopId, this.shopName});

  final List<CartItem> items;
  final String? shopId;
  final String? shopName;

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => items.fold(0, (sum, i) => sum + i.lineTotal);
  bool get isEmpty => items.isEmpty;

  CartState copyWith({List<CartItem>? items, String? shopId, String? shopName}) => CartState(
        items: items ?? this.items,
        shopId: shopId ?? this.shopId,
        shopName: shopName ?? this.shopName,
      );
}

/// Result returned when adding an item, so the UI can react (e.g. show a
/// confirmation dialog when switching shops mid-cart).
enum AddToCartResult { added, updated, needsCartClearConfirmation }

class CartController extends StateNotifier<CartState> {
  CartController(this._storage) : super(const CartState()) {
    _restore();
  }

  final CartStorage _storage;

  Future<void> _restore() async {
    final items = _storage.load();
    if (items.isNotEmpty) {
      state = state.copyWith(items: items, shopId: items.first.shopId);
    }
  }

  Future<void> _persist() => _storage.save(state.items);

  AddToCartResult addItem(MenuItem item, {String? shopName, int quantity = 1, String? selectedCut}) {
    if (state.items.isNotEmpty && state.shopId != item.shopId) {
      return AddToCartResult.needsCartClearConfirmation;
    }
    final existingIndex = state.items.indexWhere(
      (i) => i.menuItemId == item.id && i.selectedCut == selectedCut,
    );
    final items = [...state.items];
    if (existingIndex != -1) {
      items[existingIndex] = items[existingIndex].copyWith(
        quantity: items[existingIndex].quantity + quantity,
      );
    } else {
      items.add(CartItem.fromMenuItem(item, quantity: quantity, selectedCut: selectedCut));
    }
    state = state.copyWith(items: items, shopId: item.shopId, shopName: shopName);
    _persist();
    return existingIndex != -1 ? AddToCartResult.updated : AddToCartResult.added;
  }

  /// Clears the cart and adds the new item — used after the user confirms
  /// switching shops.
  void replaceCartWithItem(MenuItem item, {String? shopName, int quantity = 1, String? selectedCut}) {
    state = CartState(
      items: [CartItem.fromMenuItem(item, quantity: quantity, selectedCut: selectedCut)],
      shopId: item.shopId,
      shopName: shopName,
    );
    _persist();
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }
    final items = state.items
        .map((i) => i.menuItemId == menuItemId ? i.copyWith(quantity: quantity) : i)
        .toList();
    state = state.copyWith(items: items);
    _persist();
  }

  void removeItem(String menuItemId) {
    final items = state.items.where((i) => i.menuItemId != menuItemId).toList();
    state = items.isEmpty ? const CartState() : state.copyWith(items: items);
    _persist();
  }

  void clear() {
    state = const CartState();
    _persist();
  }
}

final cartProvider = StateNotifierProvider<CartController, CartState>((ref) {
  return CartController(ref.watch(cartStorageProvider));
});
