import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'premium/surfaces.dart';

/// "Developed by D²" in the app's own colours: a quiet prefix, then the D²
/// mark in the brand gradient — crimson on light surfaces, gold on dark ones
/// (dark theme and the splash).
class DeveloperCredit extends StatelessWidget {
  const DeveloperCredit({super.key, this.onDark, this.fontSize = 13, this.alignment = MainAxisAlignment.center});

  /// Force the on-dark styling (e.g. the splash, which is always dark).
  /// Defaults to following the current theme.
  final bool? onDark;
  final double fontSize;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final dark = onDark ?? theme.brightness == Brightness.dark;
    final prefixColor = dark ? Colors.white.withValues(alpha: 0.62) : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      label: AppConstants.developerCredit,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${AppConstants.developerCreditPrefix} ',
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: fontSize,
              color: prefixColor,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          GradientText(
            AppConstants.developerName,
            gradient: dark ? palette.goldGradient : palette.brandGradient,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: fontSize + 3,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
