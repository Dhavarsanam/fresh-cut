import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order.dart';
import '../owner/owner_insights_provider.dart' show TopEntry;
import 'admin_orders_provider.dart';

/// Platform-wide aggregates for the staff admin portal's Insights tab —
/// recomputed automatically whenever orders or the shop directory change.
class PlatformInsights {
  const PlatformInsights({
    required this.ordersToday,
    required this.revenueToday,
    required this.totalOrders,
    required this.totalRevenue,
    required this.cancelledCount,
    required this.avgOrderValue,
    required this.last7DaysRevenue,
    required this.topShops,
    required this.statusBreakdown,
  });

  final int ordersToday;
  final double revenueToday;
  final int totalOrders;
  final double totalRevenue;
  final int cancelledCount;
  final double avgOrderValue;

  /// Oldest → newest, 7 entries (today last).
  final List<double> last7DaysRevenue;
  final List<TopEntry> topShops;

  /// Count of orders per status, in [OrderStatus.values] order.
  final Map<OrderStatus, int> statusBreakdown;
}

final adminInsightsProvider = Provider<PlatformInsights>((ref) {
  final orders = ref.watch(adminOrdersControllerProvider);
  final billable = orders.where((o) => o.status != OrderStatus.cancelled).toList();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  final todaysOrders = billable.where((o) => isSameDay(o.placedAt, now)).toList();

  final last7 = <double>[
    for (int i = 6; i >= 0; i--)
      billable
          .where((o) => isSameDay(o.placedAt, today.subtract(Duration(days: i))))
          .fold<double>(0, (sum, o) => sum + o.total),
  ];

  final shopRevenue = <String, double>{};
  for (final o in billable) {
    shopRevenue[o.shopName] = (shopRevenue[o.shopName] ?? 0) + o.total;
  }
  final topShops = shopRevenue.entries.map((e) => TopEntry(e.key, e.value)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final statusBreakdown = <OrderStatus, int>{
    for (final status in OrderStatus.values)
      status: orders.where((o) => o.status == status).length,
  };

  final totalRevenue = billable.fold<double>(0, (sum, o) => sum + o.total);

  return PlatformInsights(
    ordersToday: todaysOrders.length,
    revenueToday: todaysOrders.fold<double>(0, (sum, o) => sum + o.total),
    totalOrders: billable.length,
    totalRevenue: totalRevenue,
    cancelledCount: orders.length - billable.length,
    avgOrderValue: billable.isEmpty ? 0 : totalRevenue / billable.length,
    last7DaysRevenue: last7,
    topShops: topShops.take(5).toList(),
    statusBreakdown: statusBreakdown,
  );
});
