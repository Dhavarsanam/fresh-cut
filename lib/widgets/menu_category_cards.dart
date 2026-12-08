import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import 'premium/motion.dart';

IconData iconForMenuCategory(MenuCategory category) => switch (category) {
  MenuCategory.chicken => Icons.egg_outlined,
  MenuCategory.mutton => Icons.kebab_dining,
  MenuCategory.fish => Icons.set_meal,
  MenuCategory.prawn => Icons.water_drop_outlined,
  MenuCategory.crab => Icons.anchor,
  MenuCategory.beef => Icons.lunch_dining,
};

/// Horizontal row of tappable category cards above a shop's menu — the
/// customer picks a meat type (e.g. "Fish") and the menu below filters down
/// to just that category. An "All" card resets to the full, grouped menu.
/// The selected card morphs into a glowing brand-gradient tile.
class MenuCategoryCards extends StatelessWidget {
  const MenuCategoryCards({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  /// Categories present on this shop's menu, with item counts, in display
  /// order.
  final List<MapEntry<MenuCategory, int>> counts;
  final MenuCategory? selected;
  final ValueChanged<MenuCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final total = counts.fold<int>(0, (sum, e) => sum + e.value);
    return SizedBox(
      height: 112,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Entrance(
            child: _CategoryCard(
              label: 'All',
              icon: Icons.grid_view_rounded,
              count: total,
              selected: selected == null,
              onTap: () => onSelected(null),
            ),
          ),
          for (final (i, entry) in counts.indexed) ...[
            const SizedBox(width: 10),
            Entrance(
              index: i + 1,
              child: _CategoryCard(
                label: entry.key.label,
                icon: iconForMenuCategory(entry.key),
                count: entry.value,
                selected: selected == entry.key,
                onTap: () => onSelected(entry.key),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final fg = selected ? Colors.white : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count items',
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          width: 84,
          decoration: BoxDecoration(
            gradient: selected ? palette.brandGradient : null,
            color: selected ? null : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: selected ? Colors.transparent : palette.hairline),
            boxShadow: selected ? palette.glow : palette.softShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: AppMotion.medium,
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? Colors.white.withValues(alpha: 0.18) : scheme.primary.withValues(alpha: 0.08),
                    ),
                    child: AnimatedScale(
                      scale: selected ? 1.12 : 1,
                      duration: AppMotion.slow,
                      curve: AppMotion.spring,
                      child: Icon(icon, size: 20, color: selected ? Colors.white : scheme.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: fg),
                  ),
                  Text(
                    '$count items',
                    style: TextStyle(fontSize: 10.5, color: fg.withValues(alpha: 0.7), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
