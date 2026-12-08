import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../premium/motion.dart';
import '../premium/surfaces.dart';

/// Compact KPI tile for the owner Insights dashboard — a headline number is
/// almost always clearer than a chart, so stat tiles are the primary content
/// there rather than a decorative graph.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, required this.icon, this.color});

  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = color ?? scheme.primary;
    return PressScale(
      child: PremiumCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Soft tinted glow in the corner for depth.
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [tint.withValues(alpha: 0.16), tint.withValues(alpha: 0)]),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [tint.withValues(alpha: 0.85), tint],
                    ),
                    boxShadow: [BoxShadow(color: tint.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
