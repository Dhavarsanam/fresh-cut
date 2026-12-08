import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Small live-status pill: "Open" / "Closed" / "Stock low" style indicator.
/// Uses both color and text (never color alone) to stay accessible.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({
    super.key,
    required this.isOpen,
    required this.isAvailable,
    this.isSuspended = false,
  });

  final bool isOpen;
  final bool isAvailable;

  /// Set by the staff admin portal — takes priority over open/closed/stock.
  final bool isSuspended;

  @override
  Widget build(BuildContext context) {
    final (color, label, icon) = switch ((isSuspended, isOpen, isAvailable)) {
      (true, _, _) => (
        Theme.of(context).colorScheme.error,
        'Suspended',
        Icons.block,
      ),
      (false, false, _) => (
        Theme.of(context).colorScheme.error,
        'Closed',
        Icons.schedule,
      ),
      (false, true, false) => (
        AppTheme.warning,
        'Low stock',
        Icons.inventory_2_outlined,
      ),
      (false, true, true) => (AppTheme.success, 'Open now', Icons.check_circle),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
