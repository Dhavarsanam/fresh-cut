import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/order.dart';
import '../../../state/owner/owner_orders_provider.dart';
import '../../../widgets/empty_state.dart';

/// Admin panel — incoming order queue. Active orders (needing action) surface
/// above delivered/cancelled history, mirroring the customer-side
/// OrdersScreen split between "active" and "past". A search box filters both
/// sections by order id or customer name.
class OwnerOrdersScreen extends ConsumerStatefulWidget {
  const OwnerOrdersScreen({super.key, required this.shopId});
  final String shopId;

  static const _nextStatus = {
    OrderStatus.placed: (OrderStatus.confirmed, 'Confirm order'),
    OrderStatus.confirmed: (OrderStatus.preparing, 'Start preparing'),
    OrderStatus.preparing: (
      OrderStatus.outForDelivery,
      'Send out for delivery',
    ),
    OrderStatus.outForDelivery: (OrderStatus.delivered, 'Mark delivered'),
  };

  @override
  ConsumerState<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends ConsumerState<OwnerOrdersScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ownerOrdersControllerProvider(widget.shopId));
    final filtered = _query.isEmpty
        ? orders
        : orders
              .where(
                (o) =>
                    o.id.toLowerCase().contains(_query) ||
                    o.customerName.toLowerCase().contains(_query),
              )
              .toList();
    final active = filtered
        .where((o) => OwnerOrdersScreen._nextStatus.containsKey(o.status))
        .toList();
    final history = filtered
        .where((o) => !OwnerOrdersScreen._nextStatus.containsKey(o.status))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Incoming orders')),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'New customer orders for your shop will show up here.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: 'Search by order id or customer',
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
                    onChanged: (v) =>
                        setState(() => _query = v.trim().toLowerCase()),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off,
                          title: 'No matching orders',
                          message: 'Try a different order id or customer name.',
                        )
                      : ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            if (active.isNotEmpty) ...[
                              Text(
                                'Needs action',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              for (final order in active) ...[
                                _OwnerOrderCard(
                                  shopId: widget.shopId,
                                  order: order,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (history.isNotEmpty) ...[
                              Text(
                                'History',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              for (final order in history) ...[
                                _OwnerOrderCard(
                                  shopId: widget.shopId,
                                  order: order,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                            ],
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

class _OwnerOrderCard extends ConsumerWidget {
  const _OwnerOrderCard({required this.shopId, required this.order});
  final String shopId;
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final next = OwnerOrdersScreen._nextStatus[order.status];
    final isTerminal = next == null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    order.customerName.isNotEmpty
                        ? order.customerName[0].toUpperCase()
                        : '?',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '#${order.id} · ${DateFormat('MMM d, h:mm a').format(order.placedAt)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.quantity} × ${item.name}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text('₹${item.lineTotal.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            const Divider(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (!isTerminal) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => ref
                          .read(ownerOrdersControllerProvider(shopId).notifier)
                          .updateStatus(order.id, next.$1),
                      child: Text(next.$2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    tooltip: 'Cancel order',
                    icon: Icon(Icons.close, color: scheme.error),
                    onPressed: () => ref
                        .read(ownerOrdersControllerProvider(shopId).notifier)
                        .updateStatus(order.id, OrderStatus.cancelled),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      OrderStatus.delivered => AppTheme.success,
      OrderStatus.cancelled => scheme.error,
      _ => AppTheme.warning,
    };
    return Chip(
      label: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}
