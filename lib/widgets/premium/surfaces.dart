import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Frosted-glass panel: background blur, translucent tint, and a hairline
/// light edge. Use over imagery or the [AuroraBackground].
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = AppRadii.lg,
    this.blur = 18,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.borderColor,
  });

  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint ?? palette.glassTint,
            borderRadius: radius,
            border: Border.all(color: borderColor ?? palette.glassBorder),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small glass pill used for overlays on photos (rating, ETA, status).
class GlassPill extends StatelessWidget {
  const GlassPill({super.key, required this.child, this.dark = true});

  final Widget child;

  /// Dark smoked glass (for use over photos) vs. the theme's glass tint.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: AppRadii.pill,
      blur: 12,
      tint: dark ? Colors.black.withValues(alpha: 0.38) : null,
      borderColor: dark ? Colors.white.withValues(alpha: 0.16) : null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: dark ? Colors.white : null,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: dark ? Colors.white : null, size: 14),
          child: child,
        ),
      ),
    );
  }
}

/// Elevated card surface with the soft layered shadow and hairline edge.
class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = AppRadii.lg,
    this.color,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(borderRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Theme.of(context).colorScheme.surfaceContainerLowest) : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: palette.hairline),
        boxShadow: palette.softShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Slow-moving, blurred colour field ("aurora") in the brand colours, drawn
/// with a [CustomPainter]. Sits behind splash, onboarding and auth screens.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, this.child, this.colors, this.base});

  final Widget? child;
  final List<Color>? colors;
  final Color? base;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ??
        const [AppTheme.crimson, AppTheme.ember, AppTheme.gold, AppTheme.oxblood];
    final base = widget.base ?? AppTheme.ink;
    final painter = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _AuroraPainter(
          t: AppMotion.reduced(context) ? 0.2 : _controller.value,
          colors: colors,
          base: base,
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: painter),
        ?widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.t, required this.colors, required this.base});

  final double t;
  final List<Color> colors;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final shortest = size.shortestSide;
    final phase = t * 2 * math.pi;
    for (var i = 0; i < colors.length; i++) {
      final p = phase + i * (math.pi / 2);
      final center = Offset(
        size.width * (0.5 + 0.38 * math.sin(p * (i.isEven ? 1 : -1) + i)),
        size.height * (0.35 + 0.3 * math.cos(p + i * 1.3)),
      );
      final radius = shortest * (0.55 + 0.12 * math.sin(p * 2 + i));
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [colors[i].withValues(alpha: 0.75), colors[i].withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..blendMode = BlendMode.plus;
      canvas.drawCircle(center, radius, paint);
    }
    // Vignette for depth and legibility of foreground text.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: [Colors.transparent, base.withValues(alpha: 0.75)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.t != t || old.colors != colors || old.base != base;
}

/// Decorative "3D orb": a lit sphere built from layered radial gradients,
/// with a specular highlight and a contact shadow. Holds an icon.
class Orb3D extends StatelessWidget {
  const Orb3D({super.key, required this.icon, this.size = 150, this.color = AppTheme.crimson});

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final light = hsl.withLightness((hsl.lightness + 0.22).clamp(0, 1)).toColor();
    final deep = hsl.withLightness((hsl.lightness - 0.2).clamp(0, 1)).toColor();
    return SizedBox(
      width: size,
      height: size * 1.18,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Contact shadow.
          Positioned(
            bottom: 0,
            child: Container(
              width: size * 0.7,
              height: size * 0.12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.elliptical(size, size * 0.12)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 24, spreadRadius: 2)],
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.35, -0.45),
                radius: 0.95,
                colors: [light, color, deep],
                stops: const [0, 0.5, 1],
              ),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 40, spreadRadius: -4, offset: const Offset(0, 18)),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Specular highlight.
                Align(
                  alignment: const Alignment(-0.42, -0.52),
                  child: Container(
                    width: size * 0.34,
                    height: size * 0.2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.elliptical(size * 0.34, size * 0.2)),
                      gradient: RadialGradient(
                        colors: [Colors.white.withValues(alpha: 0.65), Colors.white.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
                Icon(
                  icon,
                  size: size * 0.42,
                  color: Colors.white,
                  shadows: [Shadow(color: deep.withValues(alpha: 0.8), blurRadius: 12, offset: const Offset(0, 6))],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Text painted with a gradient fill (used for the wordmark and accents).
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.gradient, this.style, this.textAlign});

  final String text;
  final Gradient gradient;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(Offset.zero & bounds.size),
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}
