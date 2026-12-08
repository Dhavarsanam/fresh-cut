import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/meat_subtype.dart';
import 'menu_category_cards.dart' show iconForMenuCategory;

/// One accordion row for a single meat category: tapping the header reveals
/// its subtype chips. Used nested inside [ShopCard] to browse a shop's meat
/// varieties without leaving the shop list.
class MeatCategoryAccordionCard extends StatefulWidget {
  const MeatCategoryAccordionCard({
    super.key,
    required this.category,
    required this.onSubtypeTap,
  });

  final MenuCategory category;
  final ValueChanged<MeatSubtype> onSubtypeTap;

  @override
  State<MeatCategoryAccordionCard> createState() => _MeatCategoryAccordionCardState();
}

class _MeatCategoryAccordionCardState extends State<MeatCategoryAccordionCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtypes = widget.category.subtypes;

    return Container(
      decoration: BoxDecoration(
        color: _open ? scheme.primaryContainer.withValues(alpha: 0.35) : scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _open ? scheme.primary : scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: widget.category.label,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(iconForMenuCategory(widget.category), size: 20, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.category.label,
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${subtypes.length} varieties',
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: 6),
                    Icon(_open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 20),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final subtype in subtypes)
                    ActionChip(
                      label: Text(subtype.name),
                      onPressed: () => widget.onSubtypeTap(subtype),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
