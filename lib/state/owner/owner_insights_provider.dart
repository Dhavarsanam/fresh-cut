import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order.dart';
import 'owner_orders_provider.dart';

class TopEntry {
  const TopEntry(this.label, this.value);
  final String label;
  final double value;
}

/// Aggregates purely derived from the owner's order list — recomputes
/// automatically whenever [ownerOrdersControllerProvider] changes.
class ShopInsights {
  const ShopInsights({
    required this.ordersToday,
    required this.revenueToday,
    required this.totalOrders,
    required this.totalRevenue,
    required this.cancelledCount,
    required this.avgOrderValue,
    required this.last7DaysRevenue,
    required this.topItems,
    required this.topCustomers,
  });

  final int ordersToday;
  final double revenueToday;
  final int totalOrders;
  final double totalRevenue;
  final int cancelledCount;
  final double avgOrderValue;

  /// Oldest → newest, 7 entries (today last).
  final List<double> last7DaysRevenue;
  final List<TopEntry> topItems;
  final List<TopEntry> topCustomers;
}

final ownerInsightsProvider = Provider.family<ShopInsights, String>((ref, shopId) {
  final orders = ref.watch(ownerOrdersControllerProvider(shopId));
  final billable = orders.where((o) => o.status != OrderStatus.cancelled).toList();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  final todaysOrders = billable.where((o) => isSameDay(o.placedAt, now)).toList();

  final last7 = <double>[
    for (int i = 6; i >= 0; i--)
      billable
          .where((o) => isSameDay(o.placedAt, today.subtract(Duration(days: i))))
          .fold<double>(0, (sum, o) => sum + o.total),
  ];

  final itemCounts = <String, double>{};
  for (final o in billable) {
    for (final item in o.items) {
      itemCounts[item.name] = (itemCounts[item.name] ?? 0) + item.quantity;
    }
  }
  final topItems = itemCounts.entries.map((e) => TopEntry(e.key, e.value)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final customerSpend = <String, double>{};
  for (final o in billable) {
    customerSpend[o.customerName] = (customerSpend[o.customerName] ?? 0) + o.total;
  }
  final topCustomers = customerSpend.entries.map((e) => TopEntry(e.key, e.value)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final totalRevenue = billable.fold<double>(0, (sum, o) => sum + o.total);

  return ShopInsights(
    ordersToday: todaysOrders.length,
    revenueToday: todaysOrders.fold<double>(0, (sum, o) => sum + o.total),
    totalOrders: billable.length,
    totalRevenue: totalRevenue,
    cancelledCount: orders.length - billable.length,
    avgOrderValue: billable.isEmpty ? 0 : totalRevenue / billable.length,
    last7DaysRevenue: last7,
    topItems: topItems.take(5).toList(),
    topCustomers: topCustomers.take(5).toList(),
  );
});
