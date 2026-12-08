import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/menu_item.dart';
import '../models/shop.dart';
import 'location_provider.dart';
import 'service_providers.dart';

class ShopFilter {
  const ShopFilter({
    this.query = '',
    this.sort = ShopSortOption.distance,
    this.openNowOnly = false,
  });

  final String query;
  final ShopSortOption sort;
  final bool openNowOnly;

  ShopFilter copyWith({String? query, ShopSortOption? sort, bool? openNowOnly}) => ShopFilter(
        query: query ?? this.query,
        sort: sort ?? this.sort,
        openNowOnly: openNowOnly ?? this.openNowOnly,
      );
}

final shopFilterProvider = StateProvider<ShopFilter>((ref) => const ShopFilter());

/// Fetches nearby shops once we know the user's (real or approximate)
/// location. Re-fetches automatically whenever location changes.
final nearbyShopsProvider = FutureProvider<List<Shop>>((ref) async {
  final locationState = ref.watch(locationControllerProvider);
  if (locationState is! LocationGranted) return const [];
  final service = ref.watch(shopServiceProvider);
  return service.fetchNearbyShops(lat: locationState.lat, lng: locationState.lng);
});

/// Applies search + sort + filter on top of the raw nearby list, entirely
/// client-side so the UI feels instant while typing/toggling.
final filteredShopsProvider = Provider<AsyncValue<List<Shop>>>((ref) {
  final async = ref.watch(nearbyShopsProvider);
  final filter = ref.watch(shopFilterProvider);
  return async.whenData((shops) {
    var result = shops.where((s) {
      if (filter.openNowOnly && !s.isOpenNow) return false;
      if (filter.query.isEmpty) return true;
      final q = filter.query.toLowerCase();
      return s.name.toLowerCase().contains(q) || s.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();

    result.sort((a, b) {
      switch (filter.sort) {
        case ShopSortOption.distance:
          return (a.distanceKm ?? double.infinity).compareTo(b.distanceKm ?? double.infinity);
        case ShopSortOption.ratingHighToLow:
          return b.rating.compareTo(a.rating);
        case ShopSortOption.etaFastest:
          return a.etaMinutes.compareTo(b.etaMinutes);
      }
    });
    return result;
  });
});

final shopDetailProvider = FutureProvider.family<Shop, String>((ref, shopId) async {
  final service = ref.watch(shopServiceProvider);
  return service.fetchShopDetail(shopId);
});

final shopMenuProvider = FutureProvider.family<List<MenuItem>, String>((ref, shopId) async {
  final service = ref.watch(shopServiceProvider);
  return service.fetchMenu(shopId);
});
