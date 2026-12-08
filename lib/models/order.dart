import 'package:equatable/equatable.dart';
import 'cart_item.dart';

enum OrderStatus { placed, confirmed, preparing, outForDelivery, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.placed => 'Order placed',
    OrderStatus.confirmed => 'Confirmed by shop',
    OrderStatus.preparing => 'Preparing your order',
    OrderStatus.outForDelivery => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  int get step => switch (this) {
    OrderStatus.placed => 0,
    OrderStatus.confirmed => 1,
    OrderStatus.preparing => 2,
    OrderStatus.outForDelivery => 3,
    OrderStatus.delivered => 4,
    OrderStatus.cancelled => -1,
  };
}

enum PaymentMethod { cashOnDelivery, upi, card }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.cashOnDelivery => 'Cash on delivery',
    PaymentMethod.upi => 'UPI',
    PaymentMethod.card => 'Credit / Debit card',
  };
}

/// A placed order, snapshotting the cart at checkout time.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.status,
    required this.placedAt,
    required this.etaMinutes,
    required this.deliveryAddressLine,
    required this.paymentMethod,
    required this.shopLat,
    required this.shopLng,
    required this.deliveryLat,
    required this.deliveryLng,
  });

  final String id;
  final String shopId;
  final String shopName;
  final String customerName;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final OrderStatus status;
  final DateTime placedAt;
  final int etaMinutes;
  final String deliveryAddressLine;
  final PaymentMethod paymentMethod;

  /// Pickup (shop) and drop-off (delivery address) coordinates, used to draw
  /// the open-source OSM route on the tracking screen.
  final double shopLat;
  final double shopLng;
  final double deliveryLat;
  final double deliveryLng;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  Order copyWith({OrderStatus? status}) => Order(
    id: id,
    shopId: shopId,
    shopName: shopName,
    customerName: customerName,
    items: items,
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    tax: tax,
    total: total,
    status: status ?? this.status,
    placedAt: placedAt,
    etaMinutes: etaMinutes,
    deliveryAddressLine: deliveryAddressLine,
    paymentMethod: paymentMethod,
    shopLat: shopLat,
    shopLng: shopLng,
    deliveryLat: deliveryLat,
    deliveryLng: deliveryLng,
  );

  @override
  List<Object?> get props => [id, status, total, placedAt];
}