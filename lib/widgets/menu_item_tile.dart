import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import 'premium/motion.dart';
import 'premium/surfaces.dart';

/// One row inside [MenuList]. Tapping opens MenuItemDetailScreen; the
/// trailing "+" adds a default quantity of 1 directly from the list for
/// a fast repeat-order path.
class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onQuickAdd,
  });

  final MenuItem item;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Opacity(
      opacity: item.isAvailable ? 1 : 0.5,
      child: PressScale(
        enabled: item.isAvailable,
        scale: 0.98,
        child: PremiumCard(
          child: InkWell(
            onTap: item.isAvailable ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Image.network(
                      item.imageUrl,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 88,
                        height: 88,
                        color: scheme.surfaceContainerHighest,
                        child: const Icon(Icons.set_meal_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.isFeatured)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.local_fire_department_rounded, size: 14, color: AppTheme.ember),
                                const SizedBox(width: 2),
                                GradientText(
                                  'BESTSELLER',
                                  gradient: context.palette.brandGradient,
                                  style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1),
                                ),
                              ],
                            ),
                          ),
                        Text(item.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Text(item.formattedPrice, style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary)),
                        if (!item.isAvailable)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text('Currently unavailable',
                                style: theme.textTheme.labelSmall?.copyWith(color: scheme.error)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 44),
                      child: _QuickAddButton(enabled: item.isAvailable, onTap: onQuickAdd),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gradient "+" that spins a quarter turn and pops when tapped.
class _QuickAddButton extends StatefulWidget {
  const _QuickAddButton({required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<_QuickAddButton> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'Add to cart',
      child: PopOnChange(
        trigger: _taps,
        child: AnimatedRotation(
          turns: _taps * 0.25,
          duration: AppMotion.slow,
          curve: AppMotion.spring,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: widget.enabled ? palette.brandGradient : null,
              color: widget.enabled ? null : scheme.surfaceContainerHighest,
              boxShadow: widget.enabled ? palette.glow : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.enabled
                    ? () {
                        HapticFeedback.mediumImpact();
                        setState(() => _taps++);
                        widget.onTap();
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Icon(Icons.add_rounded, size: 20, color: widget.enabled ? Colors.white : scheme.outline),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
