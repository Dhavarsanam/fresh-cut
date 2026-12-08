import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'admin_login_screen.dart';
import 'login_screen.dart';

/// Screen 3 — Auth landing. A horizontally-swipeable pair of pages: the
/// customer [LoginScreen] on the left (default) and the separate
/// [AdminLoginScreen] on the right. Swiping is the only way in — there's
/// no visible admin button — so the staff portal stays out of the way for
/// the overwhelming majority of users who are customers.
class AuthLandingScreen extends StatefulWidget {
  const AuthLandingScreen({super.key});

  @override
  State<AuthLandingScreen> createState() => _AuthLandingScreenState();
}

class _AuthLandingScreenState extends State<AuthLandingScreen> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _pageController.animateToPage(page, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ColoredBox(
          color: Colors.black,
          child: PageView(
            controller: _pageController,
            onPageChanged: (page) => setState(() => _page = page),
            children: [
              _CubeFace(controller: _pageController, index: 0, child: const LoginScreen()),
              _CubeFace(controller: _pageController, index: 1, child: const AdminLoginScreen()),
            ],
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 12,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Dot(active: _page == 0, onTap: () => _goTo(0)),
                  const SizedBox(width: 6),
                  _Dot(active: _page == 1, onTap: () => _goTo(1)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Rotates a page about its shared edge as the PageView scrolls, so the
/// customer and staff logins read as two faces of a turning cube.
class _CubeFace extends StatelessWidget {
  const _CubeFace({required this.controller, required this.index, required this.child});
  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = controller.hasClients && controller.position.haveDimensions ? controller.page ?? 0 : 0.0;
        final delta = (index - page).clamp(-1.0, 1.0);
        return Transform(
          alignment: delta > 0 ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(delta * math.pi / 2.4),
          child: child,
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: active ? 18 : 6,
        height: 6,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFD4A94E) : Colors.white38,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}