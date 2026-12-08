import 'package:equatable/equatable.dart';
import 'menu_item.dart';

/// A line item in the cart. Keeps a lightweight snapshot of the menu item so
/// the cart still renders correctly if pricing/availability changes later.
class CartItem extends Equatable {
  const CartItem({
    required this.menuItemId,
    required this.shopId,
    required this.name,
    required this.imageUrl,
    required this.unitPrice,
    required this.unit,
    required this.quantity,
    this.selectedCut,
    this.notes,
  });

  final String menuItemId;
  final String shopId;
  final String name;
  final String imageUrl;
  final double unitPrice;
  final String unit;
  final int quantity;
  final String? selectedCut;
  final String? notes;

  double get lineTotal => unitPrice * quantity;

  factory CartItem.fromMenuItem(MenuItem item, {int quantity = 1, String? selectedCut}) {
    return CartItem(
      menuItemId: item.id,
      shopId: item.shopId,
      name: item.name,
      imageUrl: item.imageUrl,
      unitPrice: item.pricePerUnit,
      unit: item.unit,
      quantity: quantity,
      selectedCut: selectedCut,
    );
  }

  CartItem copyWith({int? quantity, String? notes}) => CartItem(
        menuItemId: menuItemId,
        shopId: shopId,
        name: name,
        imageUrl: imageUrl,
        unitPrice: unitPrice,
        unit: unit,
        quantity: quantity ?? this.quantity,
        selectedCut: selectedCut,
        notes: notes ?? this.notes,
      );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        menuItemId: json['menuItemId'] as String,
        shopId: json['shopId'] as String,
        name: json['name'] as String,
        imageUrl: json['imageUrl'] as String,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        unit: json['unit'] as String,
        quantity: json['quantity'] as int,
        selectedCut: json['selectedCut'] as String?,
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'menuItemId': menuItemId,
        'shopId': shopId,
        'name': name,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'unit': unit,
        'quantity': quantity,
        'selectedCut': selectedCut,
        'notes': notes,
      };

  @override
  List<Object?> get props => [menuItemId, shopId, quantity, selectedCut];
}
