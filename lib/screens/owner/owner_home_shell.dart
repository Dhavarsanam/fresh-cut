import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/owner/owner_shop_provider.dart';
import 'insights/owner_insights_screen.dart';
import 'menu/owner_menu_screen.dart';
import 'orders/owner_orders_screen.dart';
import 'shop/owner_shop_profile_screen.dart';

/// Bottom-navigation shell for the shop-owner admin panel — the counterpart
/// to [HomeShell] on the customer side. Reached only by accounts with
/// [UserRole.owner] (see AppRouter's redirect).
class OwnerHomeShell extends ConsumerStatefulWidget {
  const OwnerHomeShell({super.key});

  @override
  ConsumerState<OwnerHomeShell> createState() => _OwnerHomeShellState();
}

class _OwnerHomeShellState extends ConsumerState<OwnerHomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final shopId = ref.watch(ownerShopIdProvider);
    if (shopId == null) {
      return const Scaffold(body: Center(child: Text('No shop linked to this account.')));
    }

    final pages = [
      OwnerOrdersScreen(shopId: shopId),
      OwnerMenuScreen(shopId: shopId),
      OwnerShopProfileScreen(shopId: shopId),
      OwnerInsightsScreen(shopId: shopId),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.set_meal_outlined), selectedIcon: Icon(Icons.set_meal), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insights'),
        ],
      ),
    );
  }
}
