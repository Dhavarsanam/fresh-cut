import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/menu_item.dart';
import '../../state/cart_provider.dart';
import '../../state/shop_providers.dart';
import '../../widgets/availability_badge.dart';
import '../../widgets/cart_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/menu_category_cards.dart';
import '../../widgets/menu_list.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';

/// Screen 5 — Shop detail with menu. Collapsing hero header (shared-element
/// image from ShopCard) over a scrollable menu, with a persistent CartSheet
/// once items are added. A row of category cards (Chicken, Fish, ...) above
/// the menu lets the customer jump straight to one meat type.
class ShopDetailScreen extends ConsumerStatefulWidget {
  const ShopDetailScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends ConsumerState<ShopDetailScreen> {
  MenuCategory? _selectedCategory;

  void _handleAdd(BuildContext context, WidgetRef ref, MenuItem item, String shopName) {
    final result = ref.read(cartProvider.notifier).addItem(item, shopName: shopName);
    if (result == AddToCartResult.needsCartClearConfirmation) {
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Start a new cart?'),
          content: const Text('Your cart has items from another shop. Adding this item will clear it.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                ref.read(cartProvider.notifier).replaceCartWithItem(item, shopName: shopName);
                Navigator.pop(context);
              },
              child: const Text('Start new cart'),
            ),
          ],
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${item.name} added to cart'), duration: const Duration(milliseconds: 900)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shopId = widget.shopId;
    final shopAsync = ref.watch(shopDetailProvider(shopId));
    final cart = ref.watch(cartProvider);

    return Scaffold(
      body: shopAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load shop',
          message: 'Please try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(shopDetailProvider(shopId)),
        ),
        data: (shop) {
          final menuAsync = ref.watch(shopMenuProvider(shopId));
          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverAppBar(
                pinned: true,
                stretch: true,
                expandedHeight: 320,
                backgroundColor: Theme.of(context).colorScheme.surface,
                leading: const _GlassBackButton(),
                title: _CollapsedTitle(title: shop.name),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'shop-image-${shop.id}',
                        child: Image.network(shop.imageUrl, fit: BoxFit.cover),
                      ),
                      DecoratedBox(decoration: BoxDecoration(gradient: context.palette.heroScrim)),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md + 4,
                      AppSpacing.lg,
                      AppSpacing.md + 4,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Entrance(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Text(shop.name, style: Theme.of(context).textTheme.headlineMedium)),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: AvailabilityBadge(
                                  isOpen: shop.isOpenNow,
                                  isAvailable: shop.isAvailable,
                                  isSuspended: shop.isSuspended,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Entrance(
                          index: 1,
                          child: Row(
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 16,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  shop.address,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Entrance(
                          index: 2,
                          child: _StatsStrip(
                            rating: shop.rating,
                            ratingCount: shop.ratingCount,
                            distanceKm: shop.distanceKm,
                            etaMinutes: shop.etaMinutes,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Entrance(
                          index: 3,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: shop.tags
                                .map(
                                  (t) => Chip(
                                    avatar: Icon(
                                      Icons.verified_rounded,
                                      size: 16,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                    label: Text(t),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Menu', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.sm + 4),
                        menuAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (e, st) => const Text('Could not load menu.'),
                          data: (items) {
                            if (items.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(24),
                                child: Text('No menu items listed yet.'),
                              );
                            }
                            final counts = <MenuCategory, int>{};
                            for (final item in items) {
                              counts[item.category] = (counts[item.category] ?? 0) + 1;
                            }
                            final selected = _selectedCategory;
                            final visibleItems = selected == null
                                ? items
                                : items.where((i) => i.category == selected).toList();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MenuCategoryCards(
                                  counts: counts.entries.toList(),
                                  selected: selected,
                                  onSelected: (c) => setState(() => _selectedCategory = c),
                                ),
                                const SizedBox(height: 8),
                                MenuList(
                                  items: visibleItems,
                                  showCategoryHeaders: selected == null,
                                  onItemTap: (item) => context.push(AppRoutes.menuItem(shopId, item.id)),
                                  onQuickAdd: (item) => _handleAdd(context, ref, item, shop.name),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: CartSheet(
        itemCount: cart.totalQuantity,
        subtotal: cart.subtotal,
        onTap: () => context.push(AppRoutes.cart),
      ),
    );
  }
}

/// Rating · distance · ETA in one elevated strip with dividers.
class _StatsStrip extends StatelessWidget {
  const _StatsStrip({
    required this.rating,
    required this.ratingCount,
    required this.distanceKm,
    required this.etaMinutes,
  });

  final double rating;
  final int ratingCount;
  final double? distanceKm;
  final int etaMinutes;

  @override
  Widget build(BuildContext context) {
    final distance = distanceKm == null
        ? '—'
        : distanceKm! < 1
        ? '${(distanceKm! * 1000).round()} m'
        : '${distanceKm!.toStringAsFixed(1)} km';
    final divider = Container(width: 1, height: 32, color: context.palette.hairline);
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.star_rounded,
              iconColor: AppTheme.star,
              value: '$rating',
              label: '$ratingCount ratings',
            ),
          ),
          divider,
          Expanded(
            child: _Stat(icon: Icons.near_me_rounded, value: distance, label: 'away'),
          ),
          divider,
          Expanded(
            child: _Stat(icon: Icons.bolt_rounded, value: '$etaMinutes min', label: 'delivery'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label, this.iconColor});
  final IconData icon;
  final String value;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: iconColor ?? theme.colorScheme.primary),
            const SizedBox(width: 4),
            Text(value, style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Circular frosted back button that stays legible over any photo.
class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GlassPanel(
        borderRadius: AppRadii.pill,
        tint: Colors.black.withValues(alpha: 0.3),
        borderColor: Colors.white.withValues(alpha: 0.2),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// App-bar title that only fades in once the hero image has collapsed.
class _CollapsedTitle extends StatelessWidget {
  const _CollapsedTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final settings = context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    var t = 1.0;
    if (settings != null && settings.maxExtent > settings.minExtent) {
      t = ((settings.currentExtent - settings.minExtent) / (settings.maxExtent - settings.minExtent)).clamp(0.0, 1.0);
    }
    return Opacity(
      opacity: (1 - t * 3).clamp(0.0, 1.0),
      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
