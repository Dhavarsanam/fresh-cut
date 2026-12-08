import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'premium/motion.dart';

/// Generic empty/error placeholder reused for "no shops nearby", "cart is
/// empty", "no orders yet", location errors, etc. The icon floats inside a
/// layered halo so even dead ends feel considered.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Entrance(
              child: FloatingBob(
                amplitude: 6,
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [scheme.primary.withValues(alpha: 0.16), scheme.primary.withValues(alpha: 0)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: palette.brandGradient,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      boxShadow: palette.glow,
                    ),
                    child: Icon(icon, size: 40, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Entrance(
              index: 1,
              child: Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 2,
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                textAlign: TextAlign.center,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              Entrance(
                index: 3,
                child: OutlinedButton(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
