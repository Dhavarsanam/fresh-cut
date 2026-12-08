import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../state/auth_provider.dart';
import '../../widgets/premium/floating_nav_bar.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Bottom-navigation shell hosting the three persistent tabs. Shop detail,
/// menu item, cart, checkout, and settings are pushed full-screen on top of
/// this shell (see AppRouter) rather than living inside it, so their page
/// transitions read as "drilling in" rather than a tab switch.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _pages = [HomeScreen(), OrdersScreen(), ProfileScreen()];

  Future<void> _offerAddressPrompt() async {
    final add = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add a delivery address?'),
        content: const Text(
          'Save one now so checkout is a tap faster next time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add address'),
          ),
        ],
      ),
    );
    if (add == true && mounted) context.push(AppRoutes.addAddress);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(justCompletedSignupProvider, (previous, justSignedUp) {
      if (!justSignedUp) return;
      ref.read(justCompletedSignupProvider.notifier).state = false;
      _offerAddressPrompt();
    });

    return Scaffold(
      // Content scrolls beneath the floating glass bar; Scaffold adds the
      // bar's height to MediaQuery padding so lists can inset for it.
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
        items: const [
          FloatingNavItem(icon: Icons.storefront_outlined, selectedIcon: Icons.storefront_rounded, label: 'Home'),
          FloatingNavItem(icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long_rounded, label: 'Orders'),
          FloatingNavItem(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: 'Profile'),
        ],
      ),
    );
  }
}
