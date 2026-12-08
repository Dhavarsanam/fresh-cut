import 'package:equatable/equatable.dart';

/// A meat shop / butcher listed in nearby search results.
class Shop extends Equatable {
  const Shop({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.ratingCount,
    required this.lat,
    required this.lng,
    required this.address,
    required this.tags,
    required this.isOpenNow,
    required this.isAvailable,
    required this.etaMinutes,
    required this.priceLevel,
    this.distanceKm,
    this.description = '',
    this.phone = '',
    this.businessHours = '9:00 AM – 9:00 PM',
    this.deliveryRadiusKm = 5,
    this.isSuspended = false,
  });

  final String id;
  final String name;
  final String imageUrl;
  final double rating; // 0.0 - 5.0
  final int ratingCount;
  final double lat;
  final double lng;
  final String address;
  final List<String> tags; // e.g. ["Chicken", "Mutton", "Halal"]
  final bool isOpenNow;

  /// Real-time (simulated) stock/availability signal, independent of open hours.
  final bool isAvailable;
  final int etaMinutes;
  final int priceLevel; // 1 (₹) - 3 (₹₹₹)

  /// Populated client-side once the user's location is known.
  final double? distanceKm;

  /// Owner-editable shop-profile fields (see admin panel "Shop profile" tab).
  final String description;
  final String phone;
  final String businessHours;
  final double deliveryRadiusKm;

  /// Set only by the staff admin portal — distinct from [isOpenNow] (which
  /// the owner controls themselves). A suspended shop is flagged to
  /// customers and to the owner, but the owner cannot clear it themselves.
  final bool isSuspended;

  Shop copyWith({
    double? distanceKm,
    bool? isAvailable,
    bool? isOpenNow,
    String? name,
    String? imageUrl,
    String? address,
    List<String>? tags,
    String? description,
    String? phone,
    String? businessHours,
    double? deliveryRadiusKm,
    int? etaMinutes,
    int? priceLevel,
    bool? isSuspended,
  }) {
    return Shop(
      id: id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating,
      ratingCount: ratingCount,
      lat: lat,
      lng: lng,
      address: address ?? this.address,
      tags: tags ?? this.tags,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      isAvailable: isAvailable ?? this.isAvailable,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      priceLevel: priceLevel ?? this.priceLevel,
      distanceKm: distanceKm ?? this.distanceKm,
      description: description ?? this.description,
      phone: phone ?? this.phone,
      businessHours: businessHours ?? this.businessHours,
      deliveryRadiusKm: deliveryRadiusKm ?? this.deliveryRadiusKm,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    rating,
    ratingCount,
    lat,
    lng,
    isOpenNow,
    isAvailable,
    isSuspended,
    distanceKm,
  ];
}

enum ShopSortOption { distance, ratingHighToLow, etaFastest }

extension ShopSortOptionLabel on ShopSortOption {
  String get label => switch (this) {
    ShopSortOption.distance => 'Nearest',
    ShopSortOption.ratingHighToLow => 'Top rated',
    ShopSortOption.etaFastest => 'Fastest delivery',
  };
}
