import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import '../service_providers.dart';

/// Staff admin portal — every order across every shop. Mostly read-only:
/// staff monitor, they don't advance an order through its normal lifecycle
/// (that's the owner's job) — the one exception is [cancelOrder], a
/// moderation action for orders that need staff intervention.
class AdminOrdersController extends StateNotifier<List<Order>> {
  AdminOrdersController(this._service) : super(const []) {
    refresh();
  }

  final OrderService _service;

  void refresh() => state = _service.orders;

  Future<void> cancelOrder(String orderId) async {
    await _service.updateOrderStatus(orderId: orderId, status: OrderStatus.cancelled);
    refresh();
  }
}

final adminOrdersControllerProvider =
    StateNotifierProvider<AdminOrdersController, List<Order>>((ref) {
      return AdminOrdersController(ref.watch(orderServiceProvider));
    });
