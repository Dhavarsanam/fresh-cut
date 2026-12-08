import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Plays a one-shot 3D "rise into place" when first built: fades in,
/// slides up and un-tips from a slight backwards rotation. [index] staggers
/// siblings in a list. The delay is baked into one controller via an
/// [Interval] (no Timers), so it's test-safe and cancels cleanly.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.stagger = const Duration(milliseconds: 70),
    this.maxDelay = const Duration(milliseconds: 490),
    this.offsetY = 28,
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;
  final int index;
  final Duration stagger;
  final Duration maxDelay;
  final double offsetY;
  final Duration duration;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final int _delayMs = math.min(widget.stagger.inMilliseconds * widget.index, widget.maxDelay.inMilliseconds);
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.duration.inMilliseconds + _delayMs),
  )..forward();

  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delayMs / _controller.duration!.inMilliseconds, 1, curve: Curves.easeOutQuart),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final v = _t.value;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..translateByDouble(0, (1 - v) * widget.offsetY, 0, 1)
              ..rotateX((1 - v) * 0.35),
            child: child,
          ),
        );
      },
    );
  }
}

/// Purely visual press feedback: scales [child] down while a pointer is
/// down on it. Uses [Listener] so it never competes with the child's own
/// InkWell / GestureDetector.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.scale = 0.96, this.enabled = true});

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: _down ? const Duration(milliseconds: 110) : const Duration(milliseconds: 420),
        curve: _down ? Curves.easeOut : AppMotion.spring,
        child: widget.child,
      ),
    );
  }
}

/// Re-plays a springy "pop" every time [trigger] changes — e.g. a cart
/// badge when the item count goes up.
class PopOnChange extends StatelessWidget {
  const PopOnChange({super.key, required this.trigger, required this.child});

  final Object trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      child: child,
      builder: (context, v, child) => Transform.scale(scale: 0.6 + 0.4 * v, child: child),
    );
  }
}

/// Smoothly counts between numeric values (prices, totals, KPIs) instead of
/// snapping. [format] turns the in-flight value into display text.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 650),
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: AppMotion.reduced(context) ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        format(v),
        style: (style ?? DefaultTextStyle.of(context).style).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Gentle vertical bob for decorative art (empty states, onboarding orbs).
class FloatingBob extends StatefulWidget {
  const FloatingBob({super.key, required this.child, this.amplitude = 8, this.period = const Duration(seconds: 3)});

  final Widget child;
  final double amplitude;
  final Duration period;

  @override
  State<FloatingBob> createState() => _FloatingBobState();
}

class _FloatingBobState extends State<FloatingBob> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.period)
    ..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final v = Curves.easeInOutSine.transform(_controller.value);
        return Transform.translate(offset: Offset(0, (v - 0.5) * 2 * widget.amplitude), child: child);
      },
    );
  }
}
