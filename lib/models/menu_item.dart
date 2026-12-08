import 'package:equatable/equatable.dart';

enum MenuCategory { chicken, mutton, fish, prawn, crab, beef }

extension MenuCategoryLabel on MenuCategory {
  String get label => switch (this) {
    MenuCategory.chicken => 'Chicken',
    MenuCategory.mutton => 'Mutton',
    MenuCategory.fish => 'Fish',
    MenuCategory.prawn => 'Prawn',
    MenuCategory.crab => 'Crab',
    MenuCategory.beef => 'Beef',
  };
}

/// A single sellable item on a shop's menu (e.g. "Chicken Breast Boneless").
class MenuItem extends Equatable {
  const MenuItem({
    required this.id,
    required this.shopId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.pricePerUnit,
    required this.unit,
    required this.category,
    required this.isAvailable,
    this.isFeatured = false,
    this.isFresh = true,
    this.cutOptions = const [],
  });

  final String id;
  final String shopId;
  final String name;
  final String description;
  final String imageUrl;
  final double pricePerUnit;
  final String unit; // e.g. "500 g", "1 kg", "6 pcs"
  final MenuCategory category;
  final bool isAvailable;
  final bool isFeatured;
  final bool isFresh;
  final List<String> cutOptions; // e.g. ["Curry cut", "Boneless"]

  String get formattedPrice => '₹${pricePerUnit.toStringAsFixed(0)} / $unit';

  @override
  List<Object?> get props => [
    id,
    shopId,
    name,
    pricePerUnit,
    unit,
    category,
    isAvailable,
  ];
}
