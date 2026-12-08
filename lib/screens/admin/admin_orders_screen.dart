import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../state/admin/admin_orders_provider.dart';
import '../../widgets/empty_state.dart';

enum _DateRange { all, today, last7Days, last30Days }

extension on _DateRange {
  String get label => switch (this) {
    _DateRange.all => 'All time',
    _DateRange.today => 'Today',
    _DateRange.last7Days => 'Last 7 days',
    _DateRange.last30Days => 'Last 30 days',
  };

  bool includes(DateTime placedAt) {
    if (this == _DateRange.all) return true;
    final cutoff = switch (this) {
      _DateRange.today => DateTime.now().subtract(const Duration(days: 1)),
      _DateRange.last7Days => DateTime.now().subtract(const Duration(days: 7)),
      _DateRange.last30Days => DateTime.now().subtract(const Duration(days: 30)),
      _DateRange.all => null,
    };
    return cutoff == null || placedAt.isAfter(cutoff);
  }
}

enum _OrderSort { newest, oldest, highestValue, lowestValue }

extension on _OrderSort {
  String get label => switch (this) {
    _OrderSort.newest => 'Newest first',
    _OrderSort.oldest => 'Oldest first',
    _OrderSort.highestValue => 'Highest value',
    _OrderSort.lowestValue => 'Lowest value',
  };

  int Function(Order, Order) get comparator => switch (this) {
    _OrderSort.newest => (a, b) => b.placedAt.compareTo(a.placedAt),
    _OrderSort.oldest => (a, b) => a.placedAt.compareTo(b.placedAt),
    _OrderSort.highestValue => (a, b) => b.total.compareTo(a.total),
    _OrderSort.lowestValue => (a, b) => a.total.compareTo(b.total),
  };
}

/// Orders tab of the staff admin portal — every order across every shop,
/// searchable by id/customer/shop, filterable by status/date range, sortable,
/// and exportable as CSV. Mostly read-only: staff monitor the platform
/// rather than advance an order's normal lifecycle (that's the owner's job)
/// — the exception is cancelling an order that needs staff intervention.
class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  final _search = TextEditingController();
  String _query = '';
  OrderStatus? _statusFilter;
  _DateRange _dateRange = _DateRange.all;
  _OrderSort _sort = _OrderSort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _exportCsv(List<Order> orders) async {
    final buffer = StringBuffer('Order ID,Shop,Customer,Status,Placed at,Total\n');
    for (final o in orders) {
      buffer.writeln(
        '${o.id},"${o.shopName}","${o.customerName}",${o.status.label},'
        '${DateFormat('yyyy-MM-dd HH:mm').format(o.placedAt)},${o.total.toStringAsFixed(2)}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${orders.length} orders as CSV')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(adminOrdersControllerProvider);
    final filtered = orders.where((o) {
      if (_statusFilter != null && o.status != _statusFilter) return false;
      if (!_dateRange.includes(o.placedAt)) return false;
      if (_query.isEmpty) return true;
      return o.id.toLowerCase().contains(_query) ||
          o.customerName.toLowerCase().contains(_query) ||
          o.shopName.toLowerCase().contains(_query);
    }).toList()
      ..sort(_sort.comparator);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All orders'),
        actions: [
          PopupMenuButton<_OrderSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => [
              for (final option in _OrderSort.values)
                PopupMenuItem(value: option, child: Text(option.label)),
            ],
          ),
          IconButton(
            tooltip: 'Export as CSV',
            icon: const Icon(Icons.ios_share),
            onPressed: filtered.isEmpty ? null : () => _exportCsv(filtered),
          ),
        ],
      ),
      body: Column(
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
                hintText: 'Search by order id, customer, or shop',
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
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null),
                  ),
                  for (final status in OrderStatus.values) ...[
                    const SizedBox(width: 6),
                    _FilterChip(
                      label: status.label,
                      selected: _statusFilter == status,
                      onTap: () => setState(() => _statusFilter = status),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final range in _DateRange.values) ...[
                    if (range != _DateRange.all) const SizedBox(width: 6),
                    _FilterChip(
                      label: range.label,
                      selected: _dateRange == range,
                      onTap: () => setState(() => _dateRange = range),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders found',
                    message: 'Try a different search or filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) =>
                        _AdminOrderTile(order: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _AdminOrderTile extends StatelessWidget {
  const _AdminOrderTile({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (order.status) {
      OrderStatus.delivered => AppTheme.success,
      OrderStatus.cancelled => scheme.error,
      _ => AppTheme.warning,
    };

    return Card(
      child: ListTile(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _AdminOrderDetailSheet(order: order),
        ),
        title: Text('#${order.id} · ${order.shopName}'),
        subtitle: Text(
          '${order.customerName} · ${DateFormat('MMM d, h:mm a').format(order.placedAt)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${order.total.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              order.status.label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminOrderDetailSheet extends ConsumerWidget {
  const _AdminOrderDetailSheet({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCancel =
        order.status != OrderStatus.delivered && order.status != OrderStatus.cancelled;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order #${order.id}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '${order.shopName} · ${DateFormat('MMM d, yyyy h:mm a').format(order.placedAt)}',
          ),
          const Divider(height: AppSpacing.lg),
          Text('Customer', style: Theme.of(context).textTheme.bodySmall),
          Text(
            order.customerName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Delivery address',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            order.deliveryAddressLine,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Payment', style: Theme.of(context).textTheme.bodySmall),
          Text(
            order.paymentMethod.label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const Divider(height: AppSpacing.lg),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.quantity} × ${item.name}'),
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
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '₹${order.total.toStringAsFixed(0)}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          if (canCancel) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel order'),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Cancel order #${order.id}?'),
                    content: const Text(
                      'This flags the order as cancelled and notifies the shop. '
                      'This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Keep order'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Cancel order'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref
                      .read(adminOrdersControllerProvider.notifier)
                      .cancelOrder(order.id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
