import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import 'menu_item_tile.dart';
import 'premium/motion.dart';
import 'section_header.dart';

/// Groups a shop's menu by category with sticky-feeling section headers.
/// Used on ShopDetailScreen. Rows rise in with a staggered 3D entrance.
class MenuList extends StatelessWidget {
  const MenuList({
    super.key,
    required this.items,
    required this.onItemTap,
    required this.onQuickAdd,
    this.showCategoryHeaders = true,
  });

  final List<MenuItem> items;
  final ValueChanged<MenuItem> onItemTap;
  final ValueChanged<MenuItem> onQuickAdd;

  /// False when the caller has already filtered [items] down to a single
  /// category (e.g. via [MenuCategoryCards]) — the header would just repeat
  /// what the selected category card already says.
  final bool showCategoryHeaders;

  @override
  Widget build(BuildContext context) {
    final byCategory = <MenuCategory, List<MenuItem>>{};
    for (final item in items) {
      byCategory.putIfAbsent(item.category, () => []).add(item);
    }

    var index = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in byCategory.entries) ...[
          if (showCategoryHeaders)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SectionHeader(title: entry.key.label),
            ),
          for (final item in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Entrance(
                key: ValueKey(item.id),
                index: index++,
                child: MenuItemTile(
                  item: item,
                  onTap: () => onItemTap(item),
                  onQuickAdd: () => onQuickAdd(item),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
