import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../state/owner/owner_insights_provider.dart';
import '../../../widgets/revenue_bars.dart';
import '../../../widgets/section_header.dart';
import '../../../widgets/owner/stat_tile.dart';

/// Admin panel — sales analytics and a lightweight customer view. Headline
/// numbers (stat tiles) are the primary content; the 7-day trend uses a
/// single hue and only the essential labels, per the app's chart guidelines.
class OwnerInsightsScreen extends ConsumerWidget {
  const OwnerInsightsScreen({super.key, required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(ownerInsightsProvider(shopId));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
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
              StatTile(label: "Today's orders", value: '${insights.ordersToday}', icon: Icons.today_outlined),
              StatTile(
                label: "Today's revenue",
                value: '₹${insights.revenueToday.toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                color: AppTheme.success,
              ),
              StatTile(label: 'Total orders', value: '${insights.totalOrders}', icon: Icons.receipt_long_outlined),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SectionHeader(title: 'Revenue · last 7 days'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
              child: RevenueBars(values: insights.last7DaysRevenue, dayLabels: last7DayLabels()),
            ),
          ),
          const SectionHeader(title: 'Top items'),
          if (insights.topItems.isEmpty)
            _EmptyRow(text: 'No sales yet')
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < insights.topItems.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                      title: Text(insights.topItems[i].label),
                      trailing: Text('${insights.topItems[i].value.toStringAsFixed(0)} sold'),
                    ),
                  ],
                ],
              ),
            ),
          const SectionHeader(title: 'Top customers'),
          if (insights.topCustomers.isEmpty)
            _EmptyRow(text: 'No customers yet')
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < insights.topCustomers.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Text(insights.topCustomers[i].label.isNotEmpty
                            ? insights.topCustomers[i].label[0].toUpperCase()
                            : '?'),
                      ),
                      title: Text(insights.topCustomers[i].label),
                      trailing: Text('₹${insights.topCustomers[i].value.toStringAsFixed(0)}'),
                    ),
                  ],
                ],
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
