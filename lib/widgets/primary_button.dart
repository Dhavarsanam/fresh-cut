import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import 'premium/motion.dart';

/// Standard full-width CTA button with a built-in loading state, used on
/// auth, checkout, and other primary-action screens. Brand-gradient fill
/// with a colored glow, a periodic light sheen, and press-scale feedback.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> with SingleTickerProviderStateMixin {
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _sheen.stop();
    } else if (!_sheen.isAnimating) {
      _sheen.repeat();
    }
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final enabled = widget.onPressed != null && !widget.isLoading;
    final radius = BorderRadius.circular(AppRadii.lg);
    final foreground = enabled || widget.isLoading ? Colors.white : scheme.onSurface.withValues(alpha: 0.38);

    return Semantics(
      button: true,
      enabled: enabled,
      child: PressScale(
        enabled: enabled,
        scale: 0.97,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: enabled || widget.isLoading ? palette.brandGradient : null,
            color: enabled || widget.isLoading ? null : scheme.onSurface.withValues(alpha: 0.1),
            boxShadow: enabled ? palette.glow : const [],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled
                    ? () {
                        HapticFeedback.lightImpact();
                        widget.onPressed!();
                      }
                    : null,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (enabled)
                      AnimatedBuilder(
                        animation: _sheen,
                        builder: (context, _) {
                          // Sweep runs during the first 40% of each cycle, then rests.
                          final t = (_sheen.value / 0.4).clamp(0.0, 1.0);
                          return FractionalTranslation(
                            translation: Offset(-1.2 + 2.4 * Curves.easeInOut.transform(t), 0),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: const Alignment(-1, -0.3),
                                  end: const Alignment(1, 0.3),
                                  colors: [
                                    Colors.white.withValues(alpha: 0),
                                    Colors.white.withValues(alpha: 0.22),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                  stops: const [0.35, 0.5, 0.65],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    // Top highlight for a slightly convex, glassy finish.
                    if (enabled)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [Color(0x26FFFFFF), Color(0x00FFFFFF)],
                          ),
                        ),
                      ),
                    Center(
                      child: AnimatedSwitcher(
                        duration: AppMotion.fast,
                        transitionBuilder: (child, a) => ScaleTransition(
                          scale: Tween(begin: 0.8, end: 1.0).animate(a),
                          child: FadeTransition(opacity: a, child: child),
                        ),
                        child: widget.isLoading
                            ? const SizedBox(
                                key: ValueKey('loading'),
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                              )
                            : Row(
                                key: ValueKey('label-${widget.label}'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.icon != null) ...[
                                    Icon(widget.icon, size: 20, color: foreground),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(
                                    child: Text(
                                      widget.label,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                            color: foreground,
                                            fontSize: 16,
                                            letterSpacing: 0.2,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
