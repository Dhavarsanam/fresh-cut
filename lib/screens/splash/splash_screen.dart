import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/service_providers.dart';
import '../../widgets/developer_credit.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/premium/tilt_3d.dart';

/// Screen 1 — Splash / intro.
/// A cinematic brand reveal over a moving aurora: the logo springs in and
/// floats in 3D inside an orbiting light ring, then the gold wordmark
/// tracks in. Afterwards it routes to onboarding, login, or home depending
/// on stored session state. The go_router `redirect` in AppRouter is the
/// source of truth for auth gating; this screen just decides the *first*
/// hop after the animation settles.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..forward();

  late final AnimationController _ring = AnimationController(vsync: this, duration: const Duration(seconds: 3))
    ..repeat();

  late final Animation<double> _logo = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
  );
  late final Animation<double> _word = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.35, 0.9, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _tagline = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.6, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final prefs = ref.read(prefsServiceProvider);
    if (prefs.isLoggedIn) {
      context.go(AppRoutes.home);
    } else if (prefs.hasSeenOnboarding) {
      context.go(AppRoutes.login);
    } else {
      context.go(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppTheme.ink,
      body: AuroraBackground(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _logo,
                    child: SizedBox(
                      width: 168,
                      height: 168,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _ring,
                            builder: (context, _) => CustomPaint(
                              size: const Size.square(168),
                              painter: _OrbitRingPainter(rotation: _ring.value * 2 * math.pi),
                            ),
                          ),
                          Tilt3D(
                            idle: true,
                            maxTilt: 0.3,
                            borderRadius: 30,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.crimson.withValues(alpha: 0.6),
                                    blurRadius: 40,
                                    spreadRadius: -6,
                                    offset: const Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset('assets/logo.png', width: 108, height: 108, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedBuilder(
                    animation: _word,
                    builder: (context, child) => Opacity(
                      opacity: _word.value,
                      child: Transform.translate(offset: Offset(0, 16 * (1 - _word.value)), child: child),
                    ),
                    child: GradientText(
                      'FreshCut',
                      gradient: AppPalette.light.goldGradient,
                      style: textTheme.displaySmall?.copyWith(color: Colors.white, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeTransition(
                    opacity: _tagline,
                    child: Text(
                      'PREMIUM CUTS  ·  DELIVERED FRESH',
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        letterSpacing: 3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Developer credit, pinned to the bottom of the splash.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 24),
                child: FadeTransition(
                  opacity: _tagline,
                  child: const Center(child: DeveloperCredit(onDark: true)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A thin gold ring with a bright comet arc travelling around it.
class _OrbitRingPainter extends CustomPainter {
  _OrbitRingPainter({required this.rotation});
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppTheme.gold.withValues(alpha: 0.25),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(
      rect,
      0,
      math.pi * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [AppTheme.gold.withValues(alpha: 0), AppTheme.goldLight],
          stops: const [0, 1],
          endAngle: math.pi * 0.9,
        ).createShader(rect),
    );
    final head = Offset(center.dx + radius * math.cos(math.pi * 0.9), center.dy + radius * math.sin(math.pi * 0.9));
    canvas.drawCircle(
      head,
      4,
      Paint()
        ..color = AppTheme.goldLight
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitRingPainter old) => old.rotation != rotation;
}
