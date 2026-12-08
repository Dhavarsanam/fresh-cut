import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/meat_subtype.dart';
import '../models/shop.dart';
import 'availability_badge.dart';
import 'distance_chip.dart';
import 'meat_category_accordion_card.dart';
import 'premium/surfaces.dart';
import 'premium/tilt_3d.dart';

/// The primary result card on the Home screen list. Tapping the shop info
/// opens ShopDetailScreen with a shared Hero image transition; tapping the
/// chevron instead expands the card in place into a per-category accordion
/// (Chicken -> Country Chicken/Broiler/... ) built from the shop's tags, so
/// customers can browse meat varieties without leaving the list.
///
/// The full card is a photo-led layout that tilts in 3D under the finger;
/// [compact] gives a short horizontal layout for the map view's carousel.
class ShopCard extends StatefulWidget {
  const ShopCard({super.key, required this.shop, required this.onTap, this.compact = false});

  final Shop shop;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<ShopCard> createState() => _ShopCardState();
}

class _ShopCardState extends State<ShopCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final semanticsLabel = '${shop.name}, rated ${shop.rating} stars, '
        '${shop.isOpenNow ? "open now" : "closed"}';

    if (widget.compact) {
      return PremiumCard(
        child: Semantics(
          button: true,
          label: semanticsLabel,
          child: InkWell(onTap: widget.onTap, child: _CompactBody(shop: shop)),
        ),
      );
    }

    final categories = shop.tags.map(menuCategoryFromTag).nonNulls.toList();
    final theme = Theme.of(context);

    return Tilt3D(
      maxTilt: 0.06,
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              label: semanticsLabel,
              child: InkWell(
                onTap: widget.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PhotoHeader(shop: shop),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shop.name,
                                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: shop.tags.take(3).map((t) => _Tag(label: t)).toList(),
                                ),
                                const SizedBox(height: 10),
                                // Wrap (not Row+spaceBetween) so this never hard-overflows at narrow widths.
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    DistanceChip(distanceKm: shop.distanceKm, etaMinutes: shop.etaMinutes),
                                    AvailabilityBadge(
                                      isOpen: shop.isOpenNow,
                                      isAvailable: shop.isAvailable,
                                      isSuspended: shop.isSuspended,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (categories.isNotEmpty)
                            Semantics(
                              button: true,
                              expanded: _expanded,
                              label: '${_expanded ? "Hide" : "Browse"} ${shop.name} meat varieties',
                              excludeSemantics: true,
                              child: IconButton.filledTonal(
                                onPressed: () => setState(() => _expanded = !_expanded),
                                icon: AnimatedRotation(
                                  turns: _expanded ? 0.5 : 0,
                                  duration: AppMotion.medium,
                                  curve: AppMotion.spring,
                                  child: const Icon(Icons.expand_more_rounded),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.medium,
              curve: AppMotion.emphasized,
              alignment: Alignment.topCenter,
              child: _expanded && categories.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Column(
                        children: [
                          for (final category in categories)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: MeatCategoryAccordionCard(
                                category: category,
                                onSubtypeTap: (_) => widget.onTap(),
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'shop-image-${shop.id}',
            child: _ShopImage(url: shop.imageUrl),
          ),
          DecoratedBox(decoration: BoxDecoration(gradient: context.palette.heroScrim)),
          Positioned(
            top: 12,
            right: 12,
            child: GlassPill(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: AppTheme.star),
                  const SizedBox(width: 3),
                  Text('${shop.rating}'),
                  Text(
                    '  (${shop.ratingCount})',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 12,
            child: GlassPill(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt_rounded, color: AppTheme.goldLight),
                  const SizedBox(width: 3),
                  Text('${shop.etaMinutes} min'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactBody extends StatelessWidget {
  const _CompactBody({required this.shop});
  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Hero(
            tag: 'shop-image-${shop.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: SizedBox(width: 96, height: 96, child: _ShopImage(url: shop.imageUrl)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppTheme.star),
                    const SizedBox(width: 2),
                    Text('${shop.rating} (${shop.ratingCount})', style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 4),
                DistanceChip(distanceKm: shop.distanceKm, etaMinutes: shop.etaMinutes),
                const SizedBox(height: 6),
                AvailabilityBadge(isOpen: shop.isOpenNow, isAvailable: shop.isAvailable, isSuspended: shop.isSuspended),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopImage extends StatelessWidget {
  const _ShopImage({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.network(
      url,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSync) => wasSync
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: AppMotion.slow,
              curve: Curves.easeOut,
              child: child,
            ),
      errorBuilder: (_, _, _) => Container(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.storefront_outlined, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.12)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
      ),
    );
  }
}
