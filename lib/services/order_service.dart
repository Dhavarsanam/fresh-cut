import 'dart:async';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../data/mock/mock_data.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

abstract class OrderService {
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
  });

  List<Order> get orders;

  /// Emits successive statuses to simulate a live-tracking feed.
  Stream<OrderStatus> trackOrder(String orderId);

  // --- Admin-panel seam: shop owners manage their incoming queue here. ---
  List<Order> ordersForShop(String shopId);
  Future<Order> updateOrderStatus({required String orderId, required OrderStatus status});
}

class MockOrderService implements OrderService {
  MockOrderService() {
    _orders.addAll(_seedOwnerDemoOrders());
  }

  final List<Order> _orders = [];
  final _uuid = const Uuid();

  @override
  List<Order> get orders => List.unmodifiable(_orders.reversed);

  @override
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
    await Future.delayed(AppConstants.mockNetworkDelay);
    final subtotal = items.fold<double>(0, (sum, i) => sum + i.lineTotal);
    final deliveryFee = subtotal >= AppConstants.freeDeliveryThreshold ? 0.0 : AppConstants.deliveryFee;
    final tax = subtotal * AppConstants.taxRatePercent / 100;
    final order = Order(
      id: _uuid.v4().substring(0, 8).toUpperCase(),
      shopId: shopId,
      shopName: shopName,
      customerName: customerName,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: subtotal + deliveryFee + tax,
      status: OrderStatus.placed,
      placedAt: DateTime.now(),
      etaMinutes: 30,
      deliveryAddressLine: deliveryAddressLine,
      paymentMethod: paymentMethod,
      shopLat: shopLat,
      shopLng: shopLng,
      deliveryLat: deliveryLat,
      deliveryLng: deliveryLng,
    );
    _orders.add(order);
    return order;
  }

  @override
  List<Order> ordersForShop(String shopId) =>
      List.unmodifiable(_orders.where((o) => o.shopId == shopId).toList().reversed);

  @override
  Future<Order> updateOrderStatus({required String orderId, required OrderStatus status}) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw StateError('Order $orderId not found');
    final updated = _orders[index].copyWith(status: status);
    _orders[index] = updated;
    return updated;
  }

  /// A few pre-placed orders for shop_1 (the demo owner account) so the
  /// admin panel's order queue and insights aren't empty on first login.
  List<Order> _seedOwnerDemoOrders() {
    final menu = MockData.menuByShopId['shop_1']!;
    final shop = MockData.shops.firstWhere((s) => s.id == 'shop_1');
    final now = DateTime.now();

    Order build({
      required String id,
      required String customer,
      required OrderStatus status,
      required DateTime placedAt,
      required List<MenuItem> pick,
    }) {
      final items = [for (final m in pick) CartItem.fromMenuItem(m, quantity: 1)];
      final subtotal = items.fold<double>(0, (sum, i) => sum + i.lineTotal);
      final deliveryFee = subtotal >= AppConstants.freeDeliveryThreshold ? 0.0 : AppConstants.deliveryFee;
      final tax = subtotal * AppConstants.taxRatePercent / 100;
      return Order(
        id: id,
        shopId: shop.id,
        shopName: shop.name,
        customerName: customer,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        tax: tax,
        total: subtotal + deliveryFee + tax,
        status: status,
        placedAt: placedAt,
        etaMinutes: 30,
        deliveryAddressLine: '3rd Cross, Indiranagar, Bengaluru',
        paymentMethod: PaymentMethod.upi,
        shopLat: shop.lat,
        shopLng: shop.lng,
        deliveryLat: shop.lat - 0.01,
        deliveryLng: shop.lng + 0.01,
      );
    }

    return [
      build(
        id: 'SEED001',
        customer: 'Aditi Rao',
        status: OrderStatus.placed,
        placedAt: now.subtract(const Duration(minutes: 6)),
        pick: [menu[0], menu[4]],
      ),
      build(
        id: 'SEED002',
        customer: 'Rahul Verma',
        status: OrderStatus.preparing,
        placedAt: now.subtract(const Duration(minutes: 25)),
        pick: [menu[2]],
      ),
      build(
        id: 'SEED003',
        customer: 'Meera Iyer',
        status: OrderStatus.delivered,
        placedAt: now.subtract(const Duration(hours: 5)),
        pick: [menu[1], menu[2]],
      ),
      build(
        id: 'SEED004',
        customer: 'Sanjay Gupta',
        status: OrderStatus.delivered,
        placedAt: now.subtract(const Duration(days: 1, hours: 2)),
        pick: [menu[0]],
      ),
      build(
        id: 'SEED005',
        customer: 'Aditi Rao',
        status: OrderStatus.delivered,
        placedAt: now.subtract(const Duration(days: 2, hours: 4)),
        pick: [menu[3], menu[4]],
      ),
      build(
        id: 'SEED006',
        customer: 'Kavya Nair',
        status: OrderStatus.cancelled,
        placedAt: now.subtract(const Duration(days: 3, hours: 1)),
        pick: [menu[2]],
      ),
    ];
  }

  @override
  Stream<OrderStatus> trackOrder(String orderId) async* {
    const progression = [
      OrderStatus.placed,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    for (final status in progression) {
      yield status;
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: status);
      }
      if (status != OrderStatus.delivered) {
        await Future.delayed(const Duration(seconds: 6));
      }
    }
  }
}