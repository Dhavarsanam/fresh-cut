import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/shop.dart';
import '../../state/admin/admin_shops_provider.dart';
import '../../state/service_providers.dart';
import '../../widgets/availability_badge.dart';

/// Staff admin portal — full read-only profile of one shop, plus the edit,
/// suspend/reactivate, and delete moderation actions. Reached by tapping a
/// row in [AdminShopsScreen].
class AdminShopDetailScreen extends ConsumerWidget {
  const AdminShopDetailScreen({super.key, required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shops = ref.watch(adminShopsControllerProvider);
    final shop = shops.where((s) => s.id == shopId).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(shop.isEmpty ? 'Shop' : shop.first.name),
        actions: shop.isEmpty
            ? null
            : [
                IconButton(
                  tooltip: 'Edit shop',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push(AppRoutes.adminShopEdit(shopId)),
                ),
              ],
      ),
      body: shop.isEmpty
          ? const Center(child: Text('Shop not found.'))
          : _AdminShopDetailBody(shop: shop.first),
    );
  }
}

class _AdminShopDetailBody extends ConsumerWidget {
  const _AdminShopDetailBody({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (shop.isSuspended)
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.block, color: scheme.onErrorContainer),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'This shop is currently suspended and hidden from customers.',
                      style: TextStyle(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (shop.isSuspended) const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                shop.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            AvailabilityBadge(
              isOpen: shop.isOpenNow,
              isAvailable: shop.isAvailable,
              isSuspended: shop.isSuspended,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF5A623)),
            const SizedBox(width: 2),
            Text('${shop.rating} (${shop.ratingCount} ratings)'),
            const SizedBox(width: AppSpacing.md),
            Text(
              '•' * shop.priceLevel,
              style: TextStyle(color: scheme.outline),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (shop.description.isNotEmpty) ...[
          Text(shop.description, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
        ],
        Card(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Address',
                value: shop.address,
              ),
              const Divider(height: 1),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: shop.phone.isEmpty ? '—' : shop.phone,
              ),
              const Divider(height: 1),
              _InfoRow(
                icon: Icons.schedule,
                label: 'Hours',
                value: shop.businessHours,
              ),
              const Divider(height: 1),
              _InfoRow(
                icon: Icons.delivery_dining_outlined,
                label: 'Delivery radius',
                value: '${shop.deliveryRadiusKm.toStringAsFixed(0)} km',
              ),
              const Divider(height: 1),
              _InfoRow(
                icon: Icons.timer_outlined,
                label: 'Typical ETA',
                value: '${shop.etaMinutes} min',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: shop.tags
              .map(
                (t) => Chip(
                  label: Text(t),
                  visualDensity: VisualDensity.compact,
                  side: BorderSide.none,
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
        FutureBuilder(
          future: ref.read(shopServiceProvider).fetchMenu(shop.id),
          builder: (context, snapshot) {
            final count = snapshot.data?.length;
            return Card(
              child: ListTile(
                leading: const Icon(Icons.restaurant_menu_outlined),
                title: const Text('Menu items'),
                trailing: count == null
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        '$count',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: shop.isSuspended ? AppTheme.success : scheme.error,
          ),
          icon: Icon(
            shop.isSuspended ? Icons.check_circle_outline : Icons.block,
          ),
          label: Text(shop.isSuspended ? 'Reactivate shop' : 'Suspend shop'),
          onPressed: () async {
            final action = shop.isSuspended ? 'Reactivate' : 'Suspend';
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('$action "${shop.name}"?'),
                content: Text(
                  shop.isSuspended
                      ? 'Customers will be able to see and order from this shop again.'
                      : 'This shop will be hidden from ordering and flagged to its owner until reactivated.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(action),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await ref
                  .read(adminShopsControllerProvider.notifier)
                  .setSuspended(shop, !shop.isSuspended);
            }
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete shop'),
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('Delete "${shop.name}"?'),
                content: const Text(
                  'This permanently removes the shop and its menu from the platform. '
                  'This cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: scheme.error),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await ref.read(adminShopsControllerProvider.notifier).delete(shop.id);
              if (context.mounted) Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
