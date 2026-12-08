import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import 'service_providers.dart';

class OrdersController extends StateNotifier<List<Order>> {
  OrdersController(this._service) : super(const []);

  final OrderService _service;

  Future<Order> placeOrder({
    required String shopId,
    required String shopName,
    required String customerName,
    required List<CartItem> items,
    required String deliveryAddressLine,
    required PaymentMethod paymentMethod,
    required double shopLat,
    required double shopLng,
    required double deliveryLat,
    required double deliveryLng,
  }) async {
    final order = await _service.placeOrder(
      shopId: shopId,
      shopName: shopName,
      customerName: customerName,
      items: items,
      deliveryAddressLine: deliveryAddressLine,
      paymentMethod: paymentMethod,
      shopLat: shopLat,
      shopLng: shopLng,
      deliveryLat: deliveryLat,
      deliveryLng: deliveryLng,
    );
    state = [order, ...state];
    return order;
  }

  void updateStatus(String orderId, OrderStatus status) {
    state = [
      for (final o in state)
        if (o.id == orderId) o.copyWith(status: status) else o,
    ];
  }
}

final ordersControllerProvider = StateNotifierProvider<OrdersController, List<Order>>((ref) {
  return OrdersController(ref.watch(orderServiceProvider));
});

/// Live status stream for the order-tracking screen.
final orderTrackingProvider = StreamProvider.family<OrderStatus, String>((ref, orderId) {
  final service = ref.watch(orderServiceProvider);
  return service.trackOrder(orderId).map((status) {
    ref.read(ordersControllerProvider.notifier).updateStatus(orderId, status);
    return status;
  });
});