import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../core/constants/map_tiles.dart';
import '../../state/order_provider.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';

/// Screen — Order tracking, the final step of the core flow
/// (cart → checkout → order tracking). Animates through each status as the
/// mock OrderService's stream advances.
class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.orderId});
  final String orderId;

  static const _steps = [
    (OrderStatus.placed, Icons.receipt_long, 'Order placed'),
    (OrderStatus.confirmed, Icons.storefront, 'Confirmed by shop'),
    (OrderStatus.preparing, Icons.content_cut, 'Preparing your order'),
    (OrderStatus.outForDelivery, Icons.delivery_dining, 'Out for delivery'),
    (OrderStatus.delivered, Icons.home_filled, 'Delivered'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(orderTrackingProvider(orderId)); // drives status updates as a side effect
    final orders = ref.watch(ordersControllerProvider);
    final matches = orders.where((o) => o.id == orderId).toList();
    final order = matches.isEmpty ? null : matches.first;

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #$orderId'),
        automaticallyImplyLeading: false,
        actions: [TextButton(onPressed: () => context.go(AppRoutes.home), child: const Text('Done'))],
      ),
      body: order == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Entrance(
                  child: PremiumCard(
                    borderRadius: AppRadii.xl,
                    child: SizedBox(height: 240, child: _TrackingMap(order: order)),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Entrance(index: 1, child: _EtaCard(order: order)),
                const SizedBox(height: AppSpacing.lg),
                for (var i = 0; i < _steps.length; i++)
                  _TrackingStep(
                    icon: _steps[i].$2,
                    label: _steps[i].$3,
                    isDone: order.status.step >= _steps[i].$1.step,
                    isCurrent: order.status.step == _steps[i].$1.step,
                    isLast: i == _steps.length - 1,
                  ),
                const SizedBox(height: AppSpacing.lg),
                PremiumCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order summary',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final item in order.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.quantity} × ${item.name}'),
                                Text('₹${item.lineTotal.toStringAsFixed(0)}'),
                              ],
                            ),
                          ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total', style: TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              '₹${order.total.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ],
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

/// Open-source OpenStreetMap map (via `flutter_map`, same OSM tiles used
/// across the app) showing the pickup shop, the delivery address, and a
/// courier marker that eases along the route as the order status advances.
class _TrackingMap extends StatelessWidget {
  const _TrackingMap({required this.order});
  final Order order;

  static double _progressFor(OrderStatus status) => switch (status) {
    OrderStatus.placed => 0.0,
    OrderStatus.confirmed => 0.12,
    OrderStatus.preparing => 0.28,
    OrderStatus.outForDelivery => 0.85,
    OrderStatus.delivered => 1.0,
    OrderStatus.cancelled => 0.0,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shopPoint = LatLng(order.shopLat, order.shopLng);
    final deliveryPoint = LatLng(order.deliveryLat, order.deliveryLng);
    final bounds = LatLngBounds(shopPoint, deliveryPoint);

    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(48)),
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
      ),
      children: [
        OpenMapTiles.layer(context),
        PolylineLayer(
          polylines: [
            Polyline(
              points: [shopPoint, deliveryPoint],
              strokeWidth: 3,
              color: theme.colorScheme.primary.withValues(alpha: 0.55),
              pattern: const StrokePattern.dotted(),
            ),
          ],
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _progressFor(order.status)),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          builder: (context, t, _) {
            final courierPoint = LatLng(
              shopPoint.latitude + (deliveryPoint.latitude - shopPoint.latitude) * t,
              shopPoint.longitude + (deliveryPoint.longitude - shopPoint.longitude) * t,
            );
            return MarkerLayer(
              markers: [
                Marker(
                  point: shopPoint,
                  width: 34,
                  height: 34,
                  child: _MapPin(icon: Icons.storefront, color: theme.colorScheme.secondary),
                ),
                Marker(
                  point: deliveryPoint,
                  width: 34,
                  height: 34,
                  child: _MapPin(icon: Icons.home_filled, color: theme.colorScheme.tertiary),
                ),
                if (order.status.step >= OrderStatus.outForDelivery.step && order.status != OrderStatus.cancelled)
                  Marker(
                    point: courierPoint,
                    width: 30,
                    height: 30,
                    child: _MapPin(icon: Icons.delivery_dining, color: theme.colorScheme.primary),
                  ),
              ],
            );
          },
        ),
        OpenMapTiles.attributionWidget,
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Icon(icon, color: Colors.white, size: 16),
    );
  }
}

class _TrackingStep extends StatelessWidget {
  const _TrackingStep({
    required this.icon,
    required this.label,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
  });

  final IconData icon;
  final String label;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isCurrent && !isLast) _PulseRing(color: scheme.primary),
                    AnimatedContainer(
                      duration: AppMotion.slow,
                      curve: AppMotion.emphasized,
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: isDone ? palette.brandGradient : null,
                        color: isDone ? null : scheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                        boxShadow: isCurrent ? palette.glow : null,
                      ),
                      child: AnimatedScale(
                        scale: isCurrent ? 1.1 : 1,
                        duration: AppMotion.slow,
                        curve: AppMotion.spring,
                        child: Icon(icon, size: 18, color: isDone ? Colors.white : scheme.outline),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: AnimatedFractionallySizedBox(
                      duration: AppMotion.slow,
                      curve: AppMotion.emphasized,
                      alignment: Alignment.topCenter,
                      heightFactor: isDone && !isCurrent ? 1 : 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: palette.brandGradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 11, bottom: 24),
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.medium,
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  fontSize: isCurrent ? 16 : 14,
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                  color: isDone ? scheme.onSurface : scheme.outline,
                ),
                child: Text(label),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Expanding sonar ring around the current tracking step.
class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.color});
  final Color color;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_c.value);
        return Container(
          width: 38 + 10 * t,
          height: 38 + 10 * t,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: widget.color.withValues(alpha: 0.5 * (1 - t)), width: 2),
          ),
        );
      },
    );
  }
}

/// Brand-gradient ETA panel: big arrival time, shop and drop-off address.
class _EtaCard extends StatelessWidget {
  const _EtaCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final delivered = order.status == OrderStatus.delivered;
    return PremiumCard(
      gradient: context.palette.brandGradient,
      padding: const EdgeInsets.all(AppSpacing.lg - 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  delivered ? 'DELIVERED' : 'ARRIVING IN',
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  delivered ? 'Enjoy your meal' : '~${order.etaMinutes} min',
                  style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(order.shopName, style: textTheme.titleSmall?.copyWith(color: Colors.white)),
                Text(
                  order.deliveryAddressLine,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FloatingBob(
            amplitude: 5,
            child: Orb3D(
              icon: delivered ? Icons.home_rounded : Icons.delivery_dining_rounded,
              size: 76,
              color: AppTheme.gold,
            ),
          ),
        ],
      ),
    );
  }
}
