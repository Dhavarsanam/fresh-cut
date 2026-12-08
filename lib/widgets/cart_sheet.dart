import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'premium/motion.dart';

/// Persistent mini cart bar that slides up from the bottom of ShopDetail /
/// MenuItemDetail once the cart is non-empty. Tapping opens the full
/// CartScreen. Kept as a separate widget so the slide animation is scoped
/// and reusable. Brand-gradient capsule with a glow, a popping item count
/// and a subtotal that counts up as items are added.
class CartSheet extends StatelessWidget {
  const CartSheet({
    super.key,
    required this.itemCount,
    required this.subtotal,
    required this.onTap,
  });

  final int itemCount;
  final double subtotal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(AppRadii.lg);
    return AnimatedSwitcher(
      duration: AppMotion.slow,
      switchInCurve: AppMotion.spring,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1.2), end: Offset.zero).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: itemCount == 0
          ? const SizedBox.shrink(key: ValueKey('empty'))
          : SafeArea(
              key: const ValueKey('cart'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: PressScale(
                  scale: 0.98,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: palette.brandGradient,
                      borderRadius: radius,
                      boxShadow: palette.glow,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: radius,
                        onTap: onTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              PopOnChange(
                                trigger: itemCount,
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: palette.goldGradient,
                                    borderRadius: BorderRadius.circular(AppRadii.sm),
                                  ),
                                  child: Text(
                                    '$itemCount',
                                    style: const TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w800, fontSize: 14),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      itemCount == 1 ? '1 item added' : '$itemCount items added',
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11.5, fontWeight: FontWeight.w600),
                                    ),
                                    AnimatedNumber(
                                      value: subtotal,
                                      format: (v) => '₹${v.toStringAsFixed(0)}',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17),
                                    ),
                                  ],
                                ),
                              ),
                              const Text(
                                'View cart',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
