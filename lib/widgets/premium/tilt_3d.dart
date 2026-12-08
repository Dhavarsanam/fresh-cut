import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Gives [child] a physical, perspective-correct 3D tilt that follows the
/// finger, with a moving specular glare and a springy release.
///
/// Uses a raw [Listener] rather than a gesture recognizer so it never wins
/// the gesture arena — InkWells, taps and scrolling inside keep working.
/// A drag that turns into a scroll (moves past [scrollSlop]) releases the
/// tilt so lists don't wobble while flicking. With [idle] set, the child
/// also floats gently on its own (used for hero art and the splash mark).
class Tilt3D extends StatefulWidget {
  const Tilt3D({
    super.key,
    required this.child,
    this.maxTilt = 0.14,
    this.borderRadius = AppRadii.lg,
    this.glare = true,
    this.pressScale = 0.975,
    this.idle = false,
    this.scrollSlop = 14,
  });

  final Widget child;

  /// Maximum rotation in radians on each axis.
  final double maxTilt;
  final double borderRadius;
  final bool glare;
  final double pressScale;
  final bool idle;
  final double scrollSlop;

  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> with TickerProviderStateMixin {
  // Normalised pointer position, -1..1 on each axis.
  Offset _tilt = Offset.zero;
  Offset _releaseFrom = Offset.zero;
  Offset? _downAt;
  bool _pressed = false;

  late final AnimationController _release = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..addListener(() {
      final t = Curves.elasticOut.transform(_release.value);
      setState(() => _tilt = Offset.lerp(_releaseFrom, Offset.zero, t)!);
    });

  AnimationController? _idleController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wantIdle = widget.idle && !AppMotion.reduced(context);
    if (wantIdle && _idleController == null) {
      _idleController = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    } else if (!wantIdle && _idleController != null) {
      _idleController!.dispose();
      _idleController = null;
    }
  }

  @override
  void dispose() {
    _release.dispose();
    _idleController?.dispose();
    super.dispose();
  }

  void _track(Offset local) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _release.stop();
    setState(() {
      _pressed = true;
      _tilt = Offset(
        ((local.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
        ((local.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _letGo() {
    if (!_pressed && _tilt == Offset.zero) return;
    _downAt = null;
    _releaseFrom = _tilt;
    setState(() => _pressed = false);
    _release.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;

    final idle = _idleController;
    return Listener(
      onPointerDown: (e) {
        _downAt = e.localPosition;
        _track(e.localPosition);
      },
      onPointerMove: (e) {
        final start = _downAt;
        if (start == null) return;
        if ((e.localPosition - start).distance > widget.scrollSlop) {
          _letGo();
        } else {
          _track(e.localPosition);
        }
      },
      onPointerUp: (_) => _letGo(),
      onPointerCancel: (_) => _letGo(),
      child: idle == null ? _buildTransform(Offset.zero) : AnimatedBuilder(
        animation: idle,
        builder: (context, _) {
          final phase = idle.value * 2 * math.pi;
          return _buildTransform(Offset(math.sin(phase) * 0.35, math.cos(phase) * 0.25));
        },
      ),
    );
  }

  Widget _buildTransform(Offset drift) {
    final t = _tilt + drift;
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(-t.dy * widget.maxTilt)
      ..rotateY(t.dx * widget.maxTilt);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: AnimatedScale(
        scale: _pressed ? widget.pressScale : 1,
        duration: AppMotion.fast,
        curve: AppMotion.emphasized,
        child: Stack(
          children: [
            widget.child,
            if (widget.glare)
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(t.dx, t.dy),
                          radius: 1.1,
                          colors: [
                            Colors.white.withValues(alpha: 0.22 * (t.distance.clamp(0.0, 1.0))),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
