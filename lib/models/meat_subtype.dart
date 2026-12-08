import 'menu_item.dart';

/// A named variety within a main [MenuCategory] (e.g. "Country Chicken" and
/// "Broiler" are both subtypes of [MenuCategory.chicken]).
class MeatSubtype {
  const MeatSubtype({required this.id, required this.name});

  final String id;
  final String name;
}

/// Static catalog of subtypes per main category, used to power the
/// browse-by-category accordion on shop cards. Kept separate from
/// [MenuItem.cutOptions] (which describes how a specific item is cut, e.g.
/// "Boneless") — this instead describes the breed/species variety a shop
/// might stock.
extension MeatSubtypesX on MenuCategory {
  List<MeatSubtype> get subtypes => switch (this) {
    MenuCategory.chicken => const [
      MeatSubtype(id: 'country-chicken', name: 'Country Chicken'),
      MeatSubtype(id: 'broiler', name: 'Broiler'),
      MeatSubtype(id: 'leg-piece', name: 'Leg Piece'),
      MeatSubtype(id: 'boneless', name: 'Boneless'),
    ],
    MenuCategory.mutton => const [
      MeatSubtype(id: 'goat-mutton', name: 'Goat Mutton'),
      MeatSubtype(id: 'lamb', name: 'Lamb'),
      MeatSubtype(id: 'liver', name: 'Liver'),
    ],
    MenuCategory.fish => const [
      MeatSubtype(id: 'seer', name: 'Seer Fish (Vanjaram)'),
      MeatSubtype(id: 'sardine', name: 'Sardine (Mathi)'),
      MeatSubtype(id: 'pomfret', name: 'Pomfret (Vaval)'),
      MeatSubtype(id: 'tuna', name: 'Tuna (Choora)'),
    ],
    MenuCategory.prawn => const [
      MeatSubtype(id: 'tiger-prawn', name: 'Tiger Prawn'),
      MeatSubtype(id: 'white-prawn', name: 'White Prawn'),
      MeatSubtype(id: 'jumbo-prawn', name: 'Jumbo Prawn'),
    ],
    MenuCategory.crab => const [
      MeatSubtype(id: 'sea-crab', name: 'Sea Crab'),
      MeatSubtype(id: 'mud-crab', name: 'Mud Crab'),
    ],
    MenuCategory.beef => const [
      MeatSubtype(id: 'boneless-beef', name: 'Boneless Beef'),
      MeatSubtype(id: 'bone-in-beef', name: 'Bone-in Beef'),
      MeatSubtype(id: 'tripe', name: 'Tripe'),
    ],
  };
}

/// Matches a free-text shop tag (e.g. "Chicken", "Halal") against a known
/// [MenuCategory], case-insensitively. Returns null for tags that aren't a
/// meat category (e.g. "Halal", "Delivery").
MenuCategory? menuCategoryFromTag(String tag) {
  final normalized = tag.trim().toLowerCase();
  for (final category in MenuCategory.values) {
    if (category.label.toLowerCase() == normalized) return category;
  }
  return null;
}
