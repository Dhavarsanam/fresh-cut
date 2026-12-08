import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/address/add_address_screen.dart';
import '../../screens/admin/admin_edit_shop_screen.dart';
import '../../screens/admin/admin_home_shell.dart';
import '../../screens/admin/admin_shop_detail_screen.dart';
import '../../screens/auth/auth_landing_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/home/home_shell.dart';
import '../../screens/menu/menu_item_detail_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/orders/order_tracking_screen.dart';
import '../../screens/owner/menu/edit_menu_item_screen.dart';
import '../../screens/owner/owner_home_shell.dart';
import '../../screens/legal/privacy_policy_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/shop/shop_detail_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../state/admin_auth_provider.dart';
import '../../state/auth_provider.dart';
import '../../state/service_providers.dart';

class AppRoutes {
  AppRoutes._();
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
  static const adminDashboard = '/admin/dashboard';
  static const adminShopDetailPath = '/admin/shops/:shopId';
  static const adminShopEditPath = '/admin/shops/:shopId/edit';
  static const shopDetail = '/shop/:shopId';
  static const menuItemDetail = '/shop/:shopId/item/:itemId';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const addAddress = '/checkout/add-address';
  static const orderTracking = '/orders/:orderId/track';
  static const settings = '/settings';
  static const privacy = '/privacy';
  static const ownerHome = '/owner';
  static const ownerMenuNew = '/owner/menu/new';
  static const ownerMenuItemEdit = '/owner/menu/:itemId/edit';

  static String shop(String id) => '/shop/$id';
  static String menuItem(String shopId, String itemId) =>
      '/shop/$shopId/item/$itemId';
  static String tracking(String orderId) => '/orders/$orderId/track';
  static String ownerMenuItem(String itemId) => '/owner/menu/$itemId/edit';
  static String adminShopDetail(String shopId) => '/admin/shops/$shopId';
  static String adminShopEdit(String shopId) => '/admin/shops/$shopId/edit';
}

/// Wraps GoRouter's `refreshListenable` so it can react to Riverpod state
/// (auth) without pulling go_router's own dependency-injection story in.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
    ref.listen(adminAuthControllerProvider, (_, __) => notifyListeners());
  }
}

GoRouter buildRouter(Ref ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final prefs = ref.read(prefsServiceProvider);
      final isAuthed =
          ref.read(authControllerProvider).isAuthenticated || prefs.isLoggedIn;
      final loc = state.matchedLocation;

      if (loc == AppRoutes.splash) return null; // splash decides itself
      // The privacy policy must be readable signed in or out (Play policy).
      if (loc == AppRoutes.privacy) return null;

      if (loc.startsWith('/admin')) {
        final isAdminAuthed = ref
            .read(adminAuthControllerProvider)
            .isAuthenticated;
        return isAdminAuthed ? null : AppRoutes.login;
      }

      final publicRoutes = {
        AppRoutes.onboarding,
        AppRoutes.login,
        AppRoutes.signup,
      };
      if (!isAuthed && !publicRoutes.contains(loc)) {
        return prefs.hasSeenOnboarding ? AppRoutes.login : AppRoutes.onboarding;
      }

      final isOwner = ref.read(authControllerProvider).user?.isOwner ?? false;
      if (isAuthed && publicRoutes.contains(loc)) {
        return isOwner ? AppRoutes.ownerHome : AppRoutes.home;
      }

      // Shop-owner accounts get their own admin panel and shouldn't wander
      // into the customer shell, and vice versa.
      final isOwnerRoute = loc.startsWith(AppRoutes.ownerHome);
      if (isAuthed && isOwner && !isOwnerRoute) return AppRoutes.ownerHome;
      if (isAuthed && !isOwner && isOwnerRoute) return AppRoutes.home;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _fadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const AuthLandingScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const SignupScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _fadePage(state, const HomeShell()),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        pageBuilder: (context, state) =>
            _fadePage(state, const AdminHomeShell()),
      ),
      GoRoute(
        path: AppRoutes.adminShopDetailPath,
        pageBuilder: (context, state) => _slideUpPage(
          state,
          AdminShopDetailScreen(shopId: state.pathParameters['shopId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminShopEditPath,
        pageBuilder: (context, state) => _slideUpPage(
          state,
          AdminEditShopScreen(shopId: state.pathParameters['shopId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.shopDetail,
        pageBuilder: (context, state) => _slideUpPage(
          state,
          ShopDetailScreen(shopId: state.pathParameters['shopId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.menuItemDetail,
        pageBuilder: (context, state) => _slideUpPage(
          state,
          MenuItemDetailScreen(
            shopId: state.pathParameters['shopId']!,
            itemId: state.pathParameters['itemId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.cart,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const CartScreen()),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const CheckoutScreen()),
      ),
      GoRoute(
        path: AppRoutes.addAddress,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const AddAddressScreen()),
      ),
      GoRoute(
        path: AppRoutes.orderTracking,
        pageBuilder: (context, state) => _fadePage(
          state,
          OrderTrackingScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const PrivacyPolicyScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const SettingsScreen()),
      ),
      GoRoute(
        path: AppRoutes.ownerHome,
        pageBuilder: (context, state) =>
            _fadePage(state, const OwnerHomeShell()),
      ),
      GoRoute(
        path: AppRoutes.ownerMenuNew,
        pageBuilder: (context, state) =>
            _slideUpPage(state, const EditMenuItemScreen(itemId: null)),
      ),
      GoRoute(
        path: AppRoutes.ownerMenuItemEdit,
        pageBuilder: (context, state) => _slideUpPage(
          state,
          EditMenuItemScreen(itemId: state.pathParameters['itemId']),
        ),
      ),
    ],
  );
}

/// Fade-through with a gentle zoom: the incoming page settles from 104%
/// scale while fading in. Used for top-level swaps (splash → home, tabs).
CustomTransitionPage _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 460),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.04, end: 1).animate(curved),
          child: _Recede(animation: secondaryAnimation, child: child),
        ),
      );
    },
  );
}

/// "Drill in" transition: the new page rises and fades in over the old one,
/// which recedes slightly into the background for a sense of depth.
CustomTransitionPage _slideUpPage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 340),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0, end: 1).animate(
            CurvedAnimation(parent: animation, curve: const Interval(0, 0.6, curve: Curves.easeOut)),
          ),
          child: _Recede(animation: secondaryAnimation, child: child),
        ),
      );
    },
  );
}

/// Scales and dims a page while another page is pushed over it.
class _Recede extends StatelessWidget {
  const _Recede({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        // Keep the widget structure identical at every t so the page below
        // never loses its state when a route is pushed over it.
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1 - 0.05 * t,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.22 * t)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) => buildRouter(ref));
