import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../state/cart_provider.dart';
import '../../state/shop_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/premium/tilt_3d.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';

/// Screen 6 — Menu item detail. Cut-option selection, quantity, and a
/// sticky bottom "Add to cart" CTA whose price counts up live. The product
/// photo floats as a 3D card that tilts under the finger.
class MenuItemDetailScreen extends ConsumerStatefulWidget {
  const MenuItemDetailScreen({super.key, required this.shopId, required this.itemId});
  final String shopId;
  final String itemId;

  @override
  ConsumerState<MenuItemDetailScreen> createState() => _MenuItemDetailScreenState();
}

class _MenuItemDetailScreenState extends ConsumerState<MenuItemDetailScreen> {
  int _quantity = 1;
  String? _selectedCut;

  @override
  Widget build(BuildContext context) {
    final menuAsync = ref.watch(shopMenuProvider(widget.shopId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: IconButton.filledTonal(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
      body: menuAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const EmptyState(icon: Icons.error_outline, title: 'Error', message: 'Could not load item.'),
        data: (items) {
          final matches = items.where((i) => i.id == widget.itemId).toList();
          final item = matches.isEmpty ? null : matches.first;
          if (item == null) {
            return const EmptyState(icon: Icons.help_outline, title: 'Item not found', message: 'This item may no longer be available.');
          }
          if (_selectedCut == null && item.cutOptions.isNotEmpty) {
            _selectedCut = item.cutOptions.first;
          }
          return _buildContent(context, item);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, MenuItem item) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lineTotal = item.pricePerUnit * _quantity;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.sm, AppSpacing.md + 4, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Entrance(
                  child: Tilt3D(
                    idle: true,
                    maxTilt: 0.08,
                    borderRadius: AppRadii.xl,
                    child: Container(
                      height: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        boxShadow: [
                          BoxShadow(
                            color: context.palette.shadowColor,
                            blurRadius: 40,
                            spreadRadius: -8,
                            offset: const Offset(0, 24),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              item.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: scheme.surfaceContainerHighest,
                                child: Icon(Icons.set_meal_outlined, size: 48, color: scheme.onSurfaceVariant),
                              ),
                            ),
                            DecoratedBox(decoration: BoxDecoration(gradient: context.palette.heroScrim)),
                            if (item.isFresh)
                              const Positioned(
                                left: 14,
                                bottom: 14,
                                child: GlassPill(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.eco_rounded, color: Color(0xFF8BE28F)),
                                      SizedBox(width: 4),
                                      Text('Fresh today'),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Entrance(
                  index: 1,
                  child: Text(item.name, style: theme.textTheme.headlineMedium),
                ),
                const SizedBox(height: 6),
                Entrance(
                  index: 2,
                  child: GradientText(
                    item.formattedPrice,
                    gradient: context.palette.brandGradient,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                Entrance(
                  index: 3,
                  child: Text(
                    item.description,
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
                  ),
                ),
                if (item.cutOptions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Choose a cut', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (i, cut) in item.cutOptions.indexed)
                        Entrance(
                          index: 4 + i,
                          child: _CutPill(
                            label: cut,
                            selected: _selectedCut == cut,
                            onTap: () => setState(() => _selectedCut = cut),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PremiumCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                  child: Row(
                    children: [
                      Icon(Icons.scale_rounded, color: scheme.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Quantity', style: theme.textTheme.titleMedium)),
                      QuantityStepper(
                        quantity: _quantity,
                        min: 1,
                        onChanged: (q) => setState(() => _quantity = q),
                      ),
                    ],
                  ),
                ),
                if (!item.isAvailable) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2_outlined, color: scheme.onErrorContainer),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This item is currently out of stock. Check back soon.',
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
            boxShadow: [BoxShadow(color: context.palette.shadowColor, blurRadius: 24, offset: const Offset(0, -6))],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.md, AppSpacing.md),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      AnimatedNumber(
                        value: lineTotal,
                        format: (v) => '₹${v.toStringAsFixed(0)}',
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: item.isAvailable ? 'Add to cart' : 'Out of stock',
                      icon: item.isAvailable ? Icons.shopping_bag_outlined : null,
                      onPressed: item.isAvailable
                          ? () {
                              final result = ref.read(cartProvider.notifier).addItem(
                                    item,
                                    quantity: _quantity,
                                    selectedCut: _selectedCut,
                                  );
                              if (result == AddToCartResult.needsCartClearConfirmation) {
                                _confirmSwitchShop(item);
                              } else {
                                Navigator.of(context).pop();
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmSwitchShop(MenuItem item) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Start a new cart?'),
        content: const Text('Your cart has items from another shop. Adding this item will clear it.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(cartProvider.notifier).replaceCartWithItem(item, quantity: _quantity, selectedCut: _selectedCut);
              Navigator.pop(context);
              Navigator.of(context).pop();
            },
            child: const Text('Start new cart'),
          ),
        ],
      ),
    );
  }
}

/// Selectable cut option: morphs into a gradient pill with a check.
class _CutPill extends StatelessWidget {
  const _CutPill({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(
            gradient: selected ? palette.brandGradient : null,
            color: selected ? null : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: selected ? Colors.transparent : palette.hairline),
            boxShadow: selected ? palette.glow : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: AppMotion.medium,
                      curve: AppMotion.spring,
                      child: selected
                          ? const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(Icons.check_circle_rounded, size: 16, color: Colors.white),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
