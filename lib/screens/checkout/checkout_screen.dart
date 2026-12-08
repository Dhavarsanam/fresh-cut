import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/address.dart';
import '../../models/order.dart';
import '../../state/address_provider.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/order_provider.dart';
import '../../state/shop_providers.dart';
import '../../widgets/primary_button.dart';

/// Screen 7b — Checkout. Address + payment method selection, final summary,
/// and order placement against OrderService.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _placing = false;

  Future<void> _placeOrder() async {
    final cart = ref.read(cartProvider);
    final addresses = ref.read(addressControllerProvider);
    final selectedId = ref.read(selectedAddressIdProvider);
    final address = addresses.where((a) => a.id == selectedId).toList();
    if (address.isEmpty || cart.shopId == null) return;

    setState(() => _placing = true);
    final shop = await ref.read(shopDetailProvider(cart.shopId!).future);
    final customerName = ref.read(authControllerProvider).user?.name ?? 'Guest';
    final order = await ref.read(ordersControllerProvider.notifier).placeOrder(
      shopId: cart.shopId!,
      shopName: cart.shopName ?? 'Shop',
      customerName: customerName,
      items: cart.items,
      deliveryAddressLine: address.first.formatted,
      paymentMethod: _payment,
      shopLat: shop.lat,
      shopLng: shop.lng,
      deliveryLat: address.first.lat,
      deliveryLng: address.first.lng,
    );
    ref.read(cartProvider.notifier).clear();
    if (!mounted) return;
    setState(() => _placing = false);
    context.go(AppRoutes.tracking(order.id));
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final addresses = ref.watch(addressControllerProvider);
    final selectedId = ref.watch(selectedAddressIdProvider);
    final deliveryFee = cart.subtotal >= AppConstants.freeDeliveryThreshold ? 0.0 : AppConstants.deliveryFee;
    final tax = cart.subtotal * AppConstants.taxRatePercent / 100;
    final total = cart.subtotal + deliveryFee + tax;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Deliver to', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...addresses.map((a) => _AddressTile(
            address: a,
            selected: a.id == selectedId,
            onTap: () => ref.read(selectedAddressIdProvider.notifier).state = a.id,
          )),
          // Left-aligned so it lines up with the section text above it.
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
              onPressed: () => context.push(AppRoutes.addAddress),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add new address'),
            ),
          ),
          const SizedBox(height: 12),
          Text('Payment method', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          // Grouped in a card so the radios share the same edges as the
          // address tiles and the summary card.
          Card(
            child: Column(
              children: PaymentMethod.values
                  .map(
                    (method) => RadioListTile<PaymentMethod>(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      value: method,
                      groupValue: _payment,
                      onChanged: (v) => setState(() => _payment = v!),
                      title: Text(method.label),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          Text('Order summary', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (final item in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('${item.quantity} × ${item.name}')),
                          Text('₹${item.lineTotal.toStringAsFixed(0)}'),
                        ],
                      ),
                    ),
                  if (cart.items.isNotEmpty) const Divider(),
                  _totalRow(context, 'Subtotal', cart.subtotal),
                  _totalRow(context, 'Delivery fee', deliveryFee, hint: deliveryFee == 0 ? 'Free' : null),
                  _totalRow(context, 'Taxes', tax),
                  const Divider(),
                  _totalRow(context, 'Total', total, isTotal: true),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: 'Place order · ₹${total.toStringAsFixed(0)}',
            isLoading: _placing,
            onPressed: addresses.isEmpty ? null : _placeOrder,
          ),
        ),
      ),
    );
  }

  Widget _totalRow(BuildContext context, String label, double value, {bool isTotal = false, String? hint}) {
    final style = isTotal
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(hint ?? '₹${value.toStringAsFixed(0)}', style: style)],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.address, required this.selected, required this.onTap});
  final Address address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: selected ? scheme.primaryContainer : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(address.label == 'Home' ? Icons.home_outlined : Icons.work_outline),
        title: Text(address.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(address.formatted),
        trailing: selected ? Icon(Icons.check_circle, color: scheme.primary) : null,
      ),
    );
  }
}