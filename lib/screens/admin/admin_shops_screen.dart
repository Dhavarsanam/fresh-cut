import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/shop.dart';
import '../../state/admin/admin_shops_provider.dart';
import '../../widgets/empty_state.dart';

/// Shops tab of the staff admin portal — the full shop directory (live,
/// via [ShopService], so it reflects owner edits), searchable by name, with
/// a quick suspend/reactivate toggle and a drill-down to full shop detail.
class AdminShopsScreen extends ConsumerStatefulWidget {
  const AdminShopsScreen({super.key});

  @override
  ConsumerState<AdminShopsScreen> createState() => _AdminShopsScreenState();
}

enum _ShopStatusFilter { all, open, closed, suspended }

enum _ShopSortOption { name, ratingHighToLow }

extension on _ShopStatusFilter {
  String get label => switch (this) {
    _ShopStatusFilter.all => 'All',
    _ShopStatusFilter.open => 'Open',
    _ShopStatusFilter.closed => 'Closed',
    _ShopStatusFilter.suspended => 'Suspended',
  };
}

class _AdminShopsScreenState extends ConsumerState<AdminShopsScreen> {
  final _search = TextEditingController();
  String _query = '';
  _ShopStatusFilter _statusFilter = _ShopStatusFilter.all;
  _ShopSortOption _sort = _ShopSortOption.name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(adminShopsControllerProvider);
    var filtered = _query.isEmpty
        ? shops
        : shops
              .where(
                (s) =>
                    s.name.toLowerCase().contains(_query) ||
                    s.address.toLowerCase().contains(_query),
              )
              .toList();
    filtered = filtered.where((s) {
      return switch (_statusFilter) {
        _ShopStatusFilter.all => true,
        _ShopStatusFilter.open => !s.isSuspended && s.isOpenNow,
        _ShopStatusFilter.closed => !s.isSuspended && !s.isOpenNow,
        _ShopStatusFilter.suspended => s.isSuspended,
      };
    }).toList();
    filtered.sort(switch (_sort) {
      _ShopSortOption.name => (a, b) => a.name.compareTo(b.name),
      _ShopSortOption.ratingHighToLow => (a, b) => b.rating.compareTo(a.rating),
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop directory'),
        actions: [
          PopupMenuButton<_ShopSortOption>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _ShopSortOption.name, child: Text('Name (A–Z)')),
              PopupMenuItem(
                value: _ShopSortOption.ratingHighToLow,
                child: Text('Rating (high to low)'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search shops by name or address',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      ),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final status in _ShopStatusFilter.values) ...[
                    if (status != _ShopStatusFilter.all) const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (_) => setState(() => _statusFilter = status),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'No shops found',
                    message: 'Try a different search term.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) =>
                        _AdminShopTile(shop: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminShopTile extends ConsumerWidget {
  const _AdminShopTile({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final statusColor = shop.isSuspended
        ? scheme.error
        : shop.isOpenNow
        ? AppTheme.success
        : scheme.outline;
    final statusLabel = shop.isSuspended
        ? 'Suspended'
        : (shop.isOpenNow ? 'Open' : 'Closed');

    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.adminShopDetail(shop.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withValues(alpha: 0.15),
                child: Icon(
                  shop.isSuspended ? Icons.block : Icons.storefront,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      shop.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFF5A623),
                        ),
                        Text(
                          ' ${shop.rating}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: !shop.isSuspended,
                activeTrackColor: AppTheme.success,
                onChanged: (v) async {
                  final action = v ? 'Reactivate' : 'Suspend';
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('$action "${shop.name}"?'),
                      content: Text(
                        v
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
                        .setSuspended(shop, !v);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
