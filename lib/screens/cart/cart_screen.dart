import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/cart_provider.dart';
import '../../state/connectivity_provider.dart';
import '../../widgets/cart_line_item.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/primary_button.dart';

/// Screen 7a — Cart. Editable line items with swipe-to-remove, a running
/// summary, and an offline-safe "your cart is saved locally" message.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final isOnline = ref.watch(isOnlineProvider).asData?.value ?? true;
    final deliveryFee = cart.subtotal >= AppConstants.freeDeliveryThreshold || cart.isEmpty
        ? 0.0
        : AppConstants.deliveryFee;
    final tax = cart.subtotal * AppConstants.taxRatePercent / 100;
    final total = cart.subtotal + deliveryFee + tax;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your cart'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton.icon(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Browse nearby shops and add fresh cuts to get started.',
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      if (cart.shopName != null)
                        Entrance(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: context.palette.brandGradient,
                                    borderRadius: BorderRadius.circular(AppRadii.sm),
                                  ),
                                  child: const Icon(Icons.storefront_rounded, size: 18, color: Colors.white),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ORDERING FROM',
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      Text(cart.shopName!, style: theme.textTheme.titleMedium),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Entrance(
                        index: 1,
                        child: _FreeDeliveryMeter(subtotal: cart.subtotal),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final (i, item) in cart.items.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                          child: Entrance(
                            key: ValueKey(item.menuItemId + (item.selectedCut ?? '')),
                            index: i + 2,
                            child: PremiumCard(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: CartLineItem(
                                item: item,
                                onQuantityChanged: (q) =>
                                    ref.read(cartProvider.notifier).updateQuantity(item.menuItemId, q),
                                onRemove: () => ref.read(cartProvider.notifier).removeItem(item.menuItemId),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLowest,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
                    boxShadow: [
                      BoxShadow(color: context.palette.shadowColor, blurRadius: 24, offset: const Offset(0, -6)),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SummaryRow(label: 'Subtotal', value: cart.subtotal),
                          _SummaryRow(
                            label: 'Delivery fee',
                            value: deliveryFee,
                            hint: deliveryFee == 0 ? 'Free' : null,
                          ),
                          _SummaryRow(label: 'Taxes', value: tax),
                          const Divider(height: 20),
                          _SummaryRow(label: 'Total', value: total, isTotal: true),
                          if (!isOnline)
                            const Padding(
                              padding: EdgeInsets.only(top: 8, bottom: 4),
                              child: Text(
                                "You're offline — you can review your cart, but checkout needs a connection.",
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Proceed to checkout',
                            icon: Icons.lock_outline_rounded,
                            onPressed: isOnline ? () => context.push(AppRoutes.checkout) : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Progress toward the free-delivery threshold, with a gradient fill that
/// animates as the cart grows and a celebratory state once unlocked.
class _FreeDeliveryMeter extends StatelessWidget {
  const _FreeDeliveryMeter({required this.subtotal});
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    const threshold = AppConstants.freeDeliveryThreshold;
    final progress = (subtotal / threshold).clamp(0.0, 1.0);
    final unlocked = subtotal >= threshold;
    final remaining = threshold - subtotal;

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                unlocked ? Icons.celebration_rounded : Icons.local_shipping_outlined,
                size: 18,
                color: unlocked ? AppTheme.success : theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.medium,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    unlocked
                        ? 'You\'ve unlocked free delivery'
                        : 'Add ₹${remaining.toStringAsFixed(0)} more for free delivery',
                    key: ValueKey(unlocked),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: Stack(
              children: [
                Container(height: 8, color: theme.colorScheme.surfaceContainerHigh),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: AppMotion.slow,
                  curve: AppMotion.emphasized,
                  builder: (context, v, _) => FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: unlocked
                            ? const LinearGradient(colors: [Color(0xFF66BB6A), AppTheme.success])
                            : palette.brandGradient,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.isTotal = false, this.hint});
  final String label;
  final double value;
  final bool isTotal;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isTotal
        ? theme.textTheme.titleLarge
        : theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          if (hint != null)
            Text(hint!, style: style?.copyWith(color: AppTheme.success, fontWeight: FontWeight.w800))
          else
            AnimatedNumber(value: value, format: (v) => '₹${v.toStringAsFixed(0)}', style: style),
        ],
      ),
    );
  }
}
