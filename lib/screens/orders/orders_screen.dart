import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order.dart';
import '../../state/order_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';

/// Screen 8 — Orders / order history. Active orders surface at the top with
/// a live status chip; past orders are grouped below.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersControllerProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Your orders')),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Your placed orders will show up here with live tracking.',
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg + bottomInset),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 4),
              itemBuilder: (context, i) => Entrance(
                key: ValueKey(orders[i].id),
                index: i,
                child: _OrderCard(order: orders[i]),
              ),
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final isActive = order.status != OrderStatus.delivered && order.status != OrderStatus.cancelled;

    return PressScale(
      scale: 0.98,
      child: PremiumCard(
        child: InkWell(
          onTap: () => context.push(AppRoutes.tracking(order.id)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: isActive ? palette.brandGradient : null,
                    color: isActive ? null : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    boxShadow: isActive ? palette.glow : null,
                  ),
                  child: Icon(
                    isActive ? Icons.delivery_dining_rounded : Icons.check_rounded,
                    color: isActive ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.shopName, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} · '
                        '₹${order.total.toStringAsFixed(0)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        DateFormat('MMM d, h:mm a').format(order.placedAt),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(label: order.status.label, live: isActive),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Status pill; active orders get a softly pulsing "live" dot.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.live});
  final String label;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = live ? scheme.primary : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            _PulseDot(color: color),
            const SizedBox(width: 6),
          ],
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});
  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: AppMotion.reduced(context) ? const AlwaysStoppedAnimation(1) : Tween(begin: 0.3, end: 1.0).animate(_c),
      child: Container(width: 7, height: 7, decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle)),
    );
  }
}
