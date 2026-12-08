import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/service_providers.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/primary_button.dart';

class _OnboardPage {
  const _OnboardPage(this.icon, this.title, this.body, this.color);
  final IconData icon;
  final String title;
  final String body;
  final Color color;
}

const _pages = [
  _OnboardPage(
    Icons.location_on_rounded,
    'Find butchers near you',
    'We surface trusted meat shops closest to your doorstep, sorted by distance and rating.',
    AppTheme.crimson,
  ),
  _OnboardPage(
    Icons.set_meal_rounded,
    'Fresh cuts, made to order',
    'Pick your cut, quantity, and marinade — see live availability before you order.',
    AppTheme.ember,
  ),
  _OnboardPage(
    Icons.delivery_dining_rounded,
    'Track every order',
    'Follow your order from the shop to your door with live status updates.',
    Color(0xFFB8862F),
  ),
];

/// Screen 2 — Onboarding / welcome carousel. Pages rotate like the faces of
/// a 3D prism as you swipe; each carries a lit, floating orb. Persists
/// "seen" so this never shows again after the first launch.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(prefsServiceProvider).setHasSeenOnboarding(true);
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppTheme.ink,
      body: AuroraBackground(
        colors: [_pages[_index].color, AppTheme.oxblood, AppTheme.gold, AppTheme.crimson],
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, 0),
                child: Row(
                  children: [
                    GradientText(
                      'FreshCut',
                      gradient: AppPalette.light.goldGradient,
                      style: textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(foregroundColor: Colors.white70),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final page = _controller.hasClients && _controller.position.haveDimensions
                          ? _controller.page ?? _index.toDouble()
                          : _index.toDouble();
                      final delta = (i - page).clamp(-1.0, 1.0);
                      return Opacity(
                        opacity: (1 - delta.abs() * 0.6).clamp(0.0, 1.0),
                        child: Transform(
                          alignment: delta > 0 ? Alignment.centerLeft : Alignment.centerRight,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateY(delta * math.pi / 3.2),
                          child: child,
                        ),
                      );
                    },
                    child: _PageContent(page: _pages[i]),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: AppMotion.medium,
                    curve: AppMotion.emphasized,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: i == _index ? AppPalette.light.goldGradient : null,
                      color: i == _index ? null : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: PrimaryButton(
                  label: isLast ? 'Get started' : 'Next',
                  icon: isLast ? Icons.arrow_forward_rounded : null,
                  onPressed: isLast
                      ? _finish
                      : () => _controller.nextPage(
                            duration: AppMotion.slow,
                            curve: AppMotion.gentle,
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page});
  final _OnboardPage page;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const _OrbitingSparks(),
                FloatingBob(
                  amplitude: 10,
                  child: Orb3D(icon: page.icon, color: page.color, size: 150),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.72), height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Small gold particles orbiting the orb on a tilted ellipse, passing
/// "behind" it (smaller, dimmer) and "in front" — a cheap 3D illusion.
class _OrbitingSparks extends StatefulWidget {
  const _OrbitingSparks();

  @override
  State<_OrbitingSparks> createState() => _OrbitingSparksState();
}

class _OrbitingSparksState extends State<_OrbitingSparks> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 7))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return const SizedBox.expand();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: _SparksPainter(_controller.value),
      ),
    );
  }
}

class _SparksPainter extends CustomPainter {
  _SparksPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const count = 5;
    for (var i = 0; i < count; i++) {
      final a = (t + i / count) * 2 * math.pi;
      final depth = (math.sin(a) + 1) / 2; // 0 = back, 1 = front
      final p = Offset(c.dx + math.cos(a) * size.width * 0.46, c.dy + math.sin(a) * size.height * 0.14 - 10);
      canvas.drawCircle(
        p,
        2 + 3 * depth,
        Paint()
          ..color = AppTheme.goldLight.withValues(alpha: 0.25 + 0.7 * depth)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1 + 2 * depth),
      );
    }
  }

  @override
  bool shouldRepaint(_SparksPainter old) => old.t != t;
}
