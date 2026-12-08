import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import '../service_providers.dart';

class OwnerOrdersController extends StateNotifier<List<Order>> {
  OwnerOrdersController(this._service, this._shopId) : super(const []) {
    _load();
  }

  final OrderService _service;
  final String _shopId;

  void _load() => state = _service.ordersForShop(_shopId);

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await _service.updateOrderStatus(orderId: orderId, status: status);
    _load();
  }
}

final ownerOrdersControllerProvider =
    StateNotifierProvider.family<OwnerOrdersController, List<Order>, String>((ref, shopId) {
  return OwnerOrdersController(ref.watch(orderServiceProvider), shopId);
});
