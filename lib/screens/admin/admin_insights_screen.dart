import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../state/admin/admin_insights_provider.dart';
import '../../widgets/revenue_bars.dart';
import '../../widgets/owner/stat_tile.dart';
import '../../widgets/section_header.dart';

/// Insights tab of the staff admin portal — platform-wide analytics across
/// every shop: revenue trend, top-earning shops, and the order-status mix.
/// The owner-side [OwnerInsightsScreen] is the single-shop counterpart.
class AdminInsightsScreen extends ConsumerWidget {
  const AdminInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(adminInsightsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Insights'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.5,
            children: [
              StatTile(
                label: "Today's orders",
                value: '${insights.ordersToday}',
                icon: Icons.today_outlined,
              ),
              StatTile(
                label: "Today's revenue",
                value: '₹${insights.revenueToday.toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                color: AppTheme.success,
              ),
              StatTile(
                label: 'Total orders',
                value: '${insights.totalOrders}',
                icon: Icons.receipt_long_outlined,
              ),
              StatTile(
                label: 'Avg. order value',
                value: '₹${insights.avgOrderValue.toStringAsFixed(0)}',
                icon: Icons.trending_up,
              ),
            ],
          ),
          if (insights.cancelledCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${insights.cancelledCount} cancelled order${insights.cancelledCount == 1 ? '' : 's'} (excluded above)',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SectionHeader(title: 'Revenue · last 7 days'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: RevenueBars(
                values: insights.last7DaysRevenue,
                dayLabels: last7DayLabels(),
              ),
            ),
          ),
          const SectionHeader(title: 'Top shops by revenue'),
          if (insights.topShops.isEmpty)
            _EmptyRow(text: 'No sales yet')
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < insights.topShops.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                      title: Text(insights.topShops[i].label),
                      trailing: Text('₹${insights.topShops[i].value.toStringAsFixed(0)}'),
                    ),
                  ],
                ],
              ),
            ),
          const SectionHeader(title: 'Orders by status'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (final status in OrderStatus.values)
                    _StatusRow(
                      status: status,
                      count: insights.statusBreakdown[status] ?? 0,
                      total: insights.totalOrders + insights.cancelledCount,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.status, required this.count, required this.total});
  final OrderStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fraction = total == 0 ? 0.0 : count / total;
    final color = switch (status) {
      OrderStatus.delivered => AppTheme.success,
      OrderStatus.cancelled => scheme.error,
      _ => AppTheme.warning,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(status.label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('$count', style: TextStyle(fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ),
    );
  }
}
