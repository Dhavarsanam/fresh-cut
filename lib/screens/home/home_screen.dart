import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/shop.dart';
import '../../core/constants/map_tiles.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/location_provider.dart';
import '../../state/shop_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/premium/tilt_3d.dart';
import '../../widgets/shop_card.dart';

enum _ViewMode { list, map }

/// Screen 4 — Home: location-gated nearby shop search.
/// Resolves the user's location on first build, then lets them search,
/// sort, and filter results as ShopCards (list) or pins (map).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _ViewMode _mode = _ViewMode.list;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(locationControllerProvider);
      if (state is LocationInitial) {
        ref.read(locationControllerProvider.notifier).resolve();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationControllerProvider);
    final cartCount = ref.watch(cartProvider.select((s) => s.totalQuantity));

    return Scaffold(
      // Bottom inset is applied by the scrolling content instead, so lists
      // run beneath the floating nav bar.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const OfflineBanner(),
            _Header(cartCount: cartCount, onCartTap: () => context.push(AppRoutes.cart)),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                child: KeyedSubtree(key: ValueKey(locationState.runtimeType), child: _buildBody(locationState)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(LocationState locationState) {
    return switch (locationState) {
      LocationInitial() || LocationLoading() => const _ShopListSkeleton(),
      LocationServiceOff() => EmptyState(
        icon: Icons.location_disabled,
        title: 'Location services are off',
        message: 'Turn on device location to find meat shops near you.',
        actionLabel: 'Open location settings',
        onAction: () => ref.read(locationControllerProvider.notifier).resolve(),
      ),
      LocationDenied(canRetry: final canRetry) => EmptyState(
        icon: Icons.location_off_outlined,
        title: 'Location permission needed',
        message: canRetry
            ? 'We use your location to show nearby shops and delivery times.'
            : 'Permission was denied. Enable it from app settings, or continue with an approximate location.',
        actionLabel: canRetry ? 'Grant permission' : 'Use approximate location',
        onAction: canRetry
            ? () => ref.read(locationControllerProvider.notifier).resolve()
            : () => ref.read(locationControllerProvider.notifier).useApproximateLocation(),
      ),
      LocationGranted(lat: final lat, lng: final lng) => _ResultsView(
        mode: _mode,
        onModeChanged: (m) => setState(() => _mode = m),
        userLat: lat,
        userLng: lng,
      ),
    };
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class _Header extends ConsumerWidget {
  const _Header({required this.cartCount, required this.onCartTap});
  final int cartCount;
  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = ref.watch(authControllerProvider.select((s) => s.user?.name)) ?? '';
    final firstName = name.trim().split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.md, AppSpacing.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 16, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          'DELIVER TO  ·  CURRENT LOCATION',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      firstName.isEmpty ? _greeting() : '${_greeting()}, $firstName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _CartButton(count: cartCount, onTap: onCartTap),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            borderRadius: AppRadii.lg,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search shops or cuts (e.g. mutton)',
                prefixIcon: Icon(Icons.search_rounded, color: scheme.primary),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onChanged: (v) => ref.read(shopFilterProvider.notifier).update((f) => f.copyWith(query: v)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: count == 0 ? 'Cart, empty' : 'Cart, $count items',
      excludeSemantics: true,
      child: PressScale(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: palette.brandGradient,
                borderRadius: BorderRadius.circular(AppRadii.md + 2),
                boxShadow: palette.glow,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.md + 2),
                  onTap: onTap,
                  child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                ),
              ),
            ),
            if (count > 0)
              Positioned(
                right: -6,
                top: -6,
                child: PopOnChange(
                  trigger: count,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: palette.goldGradient,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                    ),
                    child: Text(
                      '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.ink, fontSize: 11, fontWeight: FontWeight.w800),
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

/// Tighter label padding for the home filter chips so the row fits on
/// narrow phones next to the list/map toggle.
const _filterLabelPadding = EdgeInsets.only(left: 2, right: 4);

class _ResultsView extends ConsumerWidget {
  const _ResultsView({required this.mode, required this.onModeChanged, required this.userLat, required this.userLng});
  final _ViewMode mode;
  final ValueChanged<_ViewMode> onModeChanged;
  final double userLat;
  final double userLng;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopsAsync = ref.watch(filteredShopsProvider);
    final filter = ref.watch(shopFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                // Compact chips fit beside the toggle on 360–375px phones; on
                // anything narrower the right edge fades so the row reads as
                // scrollable instead of looking cut off.
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.black, Colors.black, Colors.transparent],
                    stops: [0, 0.9, 1],
                  ).createShader(bounds),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 16),
                    child: Row(
                      children: [
                        _SortMenu(current: filter.sort),
                        const SizedBox(width: 6),
                        FilterChip(
                          avatar: filter.openNowOnly ? null : const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text('Open now'),
                          selected: filter.openNowOnly,
                          visualDensity: VisualDensity.compact,
                          labelPadding: _filterLabelPadding,
                          onSelected: (v) =>
                              ref.read(shopFilterProvider.notifier).update((f) => f.copyWith(openNowOnly: v)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SegmentedButton<_ViewMode>(
                segments: const [
                  ButtonSegment(value: _ViewMode.list, icon: Icon(Icons.view_agenda_outlined), tooltip: 'List view'),
                  ButtonSegment(value: _ViewMode.map, icon: Icon(Icons.map_outlined), tooltip: 'Map view'),
                ],
                selected: {mode},
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
                ),
                onSelectionChanged: (s) => onModeChanged(s.first),
              ),
            ],
          ),
        ),
        Expanded(
          child: shopsAsync.when(
            loading: () => const _ShopListSkeleton(),
            error: (e, st) => EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'Could not load shops',
              message: 'Check your connection and try again.',
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(nearbyShopsProvider),
            ),
            data: (shops) {
              if (shops.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off,
                  title: 'No shops match your search',
                  message: 'Try a different keyword or clear filters.',
                );
              }
              return AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.emphasized,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: Tween(begin: 0.97, end: 1.0).animate(a), child: child),
                ),
                child: mode == _ViewMode.list
                    ? _ShopListView(key: const ValueKey('list'), shops: shops)
                    : _ShopMapView(key: const ValueKey('map'), shops: shops, userLat: userLat, userLng: userLng),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu({required this.current});
  final ShopSortOption current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MenuAnchor(
      builder: (context, controller, child) => ActionChip(
        avatar: const Icon(Icons.swap_vert_rounded, size: 18),
        label: Text(current.label),
        visualDensity: VisualDensity.compact,
        labelPadding: _filterLabelPadding,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: ShopSortOption.values
          .map(
            (o) => MenuItemButton(
              leadingIcon: Icon(o == current ? Icons.check_rounded : null, size: 18),
              onPressed: () => ref.read(shopFilterProvider.notifier).update((f) => f.copyWith(sort: o)),
              child: Text(o.label),
            ),
          )
          .toList(),
    );
  }
}

class _ShopListView extends StatelessWidget {
  const _ShopListView({super.key, required this.shops});
  final List<Shop> shops;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator(
      onRefresh: () async {
        // Simple pull-to-refresh: consumers can invalidate nearbyShopsProvider.
        await Future.delayed(const Duration(milliseconds: 400));
      },
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(AppSpacing.md, 4, AppSpacing.md, AppSpacing.lg + bottomInset),
        itemCount: shops.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) return const Entrance(child: _PromoBanner());
          if (i == 1) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, AppSpacing.lg, 4, AppSpacing.sm + 4),
              child: Row(
                children: [
                  Text('Nearby butchers', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      '${shops.length}',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            );
          }
          final shop = shops[i - 2];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Entrance(
              key: ValueKey(shop.id),
              index: i - 1,
              child: ShopCard(shop: shop, onTap: () => context.push(AppRoutes.shop(shop.id))),
            ),
          );
        },
      ),
    );
  }
}

/// Brand promo card with layered depth: gradient base, floating gold rings
/// and an orb, all tilting together under the finger.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Tilt3D(
      maxTilt: 0.1,
      borderRadius: AppRadii.xl,
      child: Container(
        height: 156,
        decoration: BoxDecoration(
          gradient: palette.brandGradient,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: palette.glow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: Stack(
            children: [
              Positioned(
                right: -40,
                top: -50,
                child: _Ring(size: 200, color: AppTheme.goldLight.withValues(alpha: 0.18)),
              ),
              Positioned(right: 30, bottom: -70, child: _Ring(size: 160, color: Colors.white.withValues(alpha: 0.1))),
              const Positioned(
                right: 18,
                top: 22,
                child: FloatingBob(
                  amplitude: 6,
                  child: Orb3D(icon: Icons.local_shipping_rounded, size: 92, color: AppTheme.gold),
                ),
              ),
              Padding(
                // Right inset keeps copy clear of the orb.
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg - 4, AppSpacing.md, 124, AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const GlassPill(child: Text('FRESH TODAY')),
                    const SizedBox(height: 10),
                    Text(
                      'Free delivery over ₹${AppConstants.freeDeliveryThreshold.toStringAsFixed(0)}',
                      maxLines: 2,
                      style: textTheme.headlineSmall?.copyWith(color: Colors.white, height: 1.15, fontSize: 21),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cut fresh, packed cold, at your door.',
                      style: textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 18),
      ),
    );
  }
}

/// Open-source map view: raster OpenStreetMap tiles via `flutter_map`, no
/// API key required. A shop carousel stays synced underneath so tapping
/// either a pin or a card lands on the same ShopDetailScreen.
class _ShopMapView extends StatefulWidget {
  const _ShopMapView({super.key, required this.shops, required this.userLat, required this.userLng});
  final List<Shop> shops;
  final double userLat;
  final double userLng;

  @override
  State<_ShopMapView> createState() => _ShopMapViewState();
}

class _ShopMapViewState extends State<_ShopMapView> {
  final _mapController = MapController();
  String? _selectedShopId;

  LatLng get _userLatLng => LatLng(widget.userLat, widget.userLng);

  void _focusShop(Shop shop) {
    setState(() => _selectedShopId = shop.id);
    _mapController.move(LatLng(shop.lat, shop.lng), 15);
  }

  void _zoomBy(double delta) {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom + delta);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _userLatLng,
              initialZoom: 13,
              onTap: (_, _) => setState(() => _selectedShopId = null),
            ),
            children: [
              OpenMapTiles.layer(context),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _userLatLng,
                    width: 64,
                    height: 64,
                    child: _UserLocationDot(color: theme.colorScheme.primary),
                  ),
                  for (final shop in widget.shops)
                    Marker(
                      point: LatLng(shop.lat, shop.lng),
                      width: 46,
                      height: 46,
                      alignment: Alignment.topCenter,
                      child: _ShopPin(
                        isOpen: shop.isOpenNow,
                        isSelected: shop.id == _selectedShopId,
                        onTap: () => _focusShop(shop),
                      ),
                    ),
                ],
              ),
              // Lift the attribution above the shop carousel and floating nav bar.
              Padding(
                padding: EdgeInsets.only(bottom: bottomInset + 150),
                child: OpenMapTiles.attributionWidget,
              ),
            ],
          ),
          Positioned(
            right: AppSpacing.md,
            top: AppSpacing.md,
            child: Column(
              children: [
                _MapIconButton(icon: Icons.add, tooltip: 'Zoom in', onTap: () => _zoomBy(1)),
                const SizedBox(height: 8),
                _MapIconButton(icon: Icons.remove, tooltip: 'Zoom out', onTap: () => _zoomBy(-1)),
                const SizedBox(height: 8),
                _MapIconButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Center on my location',
                  onTap: () => _mapController.move(_userLatLng, 13),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12 + bottomInset,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // A lone shop spans the content width so it sits centred;
                // several shops peek so the row reads as swipeable.
                final cardWidth = widget.shops.length == 1
                    ? constraints.maxWidth - AppSpacing.md * 2
                    : (constraints.maxWidth * 0.82).clamp(0.0, 340.0);
                return SizedBox(
                  height: 132,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.shops.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final shop = widget.shops[i];
                      return SizedBox(
                        width: cardWidth,
                        child: Entrance(
                          index: i,
                          child: ShopCard(
                            shop: shop,
                            compact: true,
                            onTap: () => context.push(AppRoutes.shop(shop.id)),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MapIconButton extends StatelessWidget {
  const _MapIconButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: context.palette.softShadow),
      child: GlassPanel(
        borderRadius: AppRadii.pill,
        child: IconButton(tooltip: tooltip, icon: Icon(icon, size: 20), onPressed: onTap),
      ),
    );
  }
}

/// "You are here" dot with an expanding sonar pulse.
class _UserLocationDot extends StatefulWidget {
  const _UserLocationDot({required this.color});
  final Color color;

  @override
  State<_UserLocationDot> createState() => _UserLocationDotState();
}

class _UserLocationDotState extends State<_UserLocationDot> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!AppMotion.reduced(context))
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = Curves.easeOut.transform(_pulse.value);
              return Container(
                width: 22 + 42 * t,
                height: 22 + 42 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.35 * (1 - t)),
                ),
              );
            },
          ),
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 2)],
          ),
        ),
      ],
    );
  }
}

class _ShopPin extends StatelessWidget {
  const _ShopPin({required this.isOpen, required this.isSelected, required this.onTap});
  final bool isOpen;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradient = isOpen
        ? (isSelected
              ? context.palette.brandGradient
              : const LinearGradient(colors: [Color(0xFF43A047), AppTheme.success]))
        : LinearGradient(colors: [theme.colorScheme.outline, theme.colorScheme.outline]);
    return Semantics(
      button: true,
      label: isOpen ? 'Open shop location' : 'Closed shop location',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          duration: AppMotion.slow,
          curve: AppMotion.spring,
          scale: isSelected ? 1.25 : 1.0,
          alignment: Alignment.bottomCenter,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (b) => gradient.createShader(Offset.zero & b.size),
            child: const Icon(
              Icons.location_on_rounded,
              size: 44,
              shadows: [Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopListSkeleton extends StatelessWidget {
  const _ShopListSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(8)),
    );
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: scheme.surfaceContainerLowest,
      period: const Duration(milliseconds: 1400),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(AppRadii.lg)),
            ),
            const SizedBox(height: 12),
            bar(180, 16),
            const SizedBox(height: 8),
            bar(120, 12),
          ],
        ),
      ),
    );
  }
}
