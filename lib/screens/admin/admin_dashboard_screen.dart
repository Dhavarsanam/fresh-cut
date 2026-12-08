import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../state/admin/admin_orders_provider.dart';
import '../../state/admin/admin_shops_provider.dart';
import '../../state/admin_auth_provider.dart';
import '../../widgets/section_header.dart';

/// Dashboard tab of the staff admin portal ([AdminHomeShell]) — an
/// at-a-glance overview of the platform: shop counts, order volume, and the
/// most recent orders across every shop. Shop and order data both come from
/// the live [ShopService]/[OrderService], so this reflects owner edits and
/// order-status changes made anywhere else in the app, not a frozen snapshot.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminAuthControllerProvider).admin;
    final shops = ref.watch(adminShopsControllerProvider);
    final orders = ref.watch(adminOrdersControllerProvider);
    final openCount = shops.where((s) => s.isOpenNow && !s.isSuspended).length;
    final suspendedCount = shops.where((s) => s.isSuspended).length;
    final today = DateTime.now();
    final ordersToday = orders.where(
      (o) =>
          o.placedAt.year == today.year &&
          o.placedAt.month == today.month &&
          o.placedAt.day == today.day,
    );
    final revenueToday = ordersToday
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(adminShopsControllerProvider.notifier).refresh();
              ref.read(adminOrdersControllerProvider.notifier).refresh();
            },
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(adminAuthControllerProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Welcome, ${admin?.name ?? 'Admin'}',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            admin?.email ?? '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Shops onboarded',
                  value: '${shops.length}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(label: 'Open now', value: '$openCount'),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  label: 'Suspended',
                  value: '$suspendedCount',
                  valueColor: suspendedCount > 0
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Total orders',
                  value: '${orders.length}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  label: 'Orders today',
                  value: '${ordersToday.length}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  label: 'Revenue today',
                  value: '₹${revenueToday.toStringAsFixed(0)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Recent orders'),
          if (orders.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Text('No orders placed yet.'),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < orders.length.clamp(0, 5); i++) ...[
                    ListTile(
                      title: Text('#${orders[i].id} · ${orders[i].shopName}'),
                      subtitle: Text(
                        '${orders[i].customerName} · ${orders[i].status.label}',
                      ),
                      trailing: Text('₹${orders[i].total.toStringAsFixed(0)}'),
                    ),
                    if (i != orders.length.clamp(0, 5) - 1)
                      const Divider(height: 1),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
