import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/menu_item.dart';
import '../../../state/owner/owner_menu_provider.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/section_header.dart';

/// Admin panel — menu & inventory management. Owners add/edit/delete items
/// and flip availability without leaving the list.
class OwnerMenuScreen extends ConsumerWidget {
  const OwnerMenuScreen({super.key, required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(ownerMenuControllerProvider(shopId));

    return Scaffold(
      appBar: AppBar(title: const Text('My menu')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.ownerMenuNew),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: menuAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Couldn\'t load menu: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.set_meal_outlined,
              title: 'No menu items yet',
              message: 'Add your first item so customers can start ordering.',
            );
          }
          final byCategory = <MenuCategory, List<MenuItem>>{};
          for (final item in items) {
            byCategory.putIfAbsent(item.category, () => []).add(item);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
            children: [
              for (final category in MenuCategory.values)
                if (byCategory[category] case final categoryItems?) ...[
                  SectionHeader(title: category.label),
                  for (final item in categoryItems) _OwnerMenuItemTile(shopId: shopId, item: item),
                  const SizedBox(height: AppSpacing.sm),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _OwnerMenuItemTile extends ConsumerWidget {
  const _OwnerMenuItemTile({required this.shopId, required this.item});
  final String shopId;
  final MenuItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: () => context.push(AppRoutes.ownerMenuItem(item.id)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            item.imageUrl,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 48,
              height: 48,
              color: scheme.surfaceContainerHighest,
              child: Icon(Icons.set_meal_outlined, color: scheme.outline),
            ),
          ),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(item.formattedPrice),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: item.isAvailable,
              onChanged: (_) => ref.read(ownerMenuControllerProvider(shopId).notifier).toggleAvailability(item),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') context.push(AppRoutes.ownerMenuItem(item.id));
                if (v == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Delete item?'),
                      content: Text('"${item.name}" will be removed from your menu.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text('Delete', style: TextStyle(color: scheme.error)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ref.read(ownerMenuControllerProvider(shopId).notifier).deleteItem(item.id);
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
