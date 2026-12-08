import '../../models/address.dart';
import '../../models/menu_item.dart';
import '../../models/shop.dart';

/// Static mock dataset standing in for a backend. Coordinates are seeded
/// around a reference point (see [LocationService.fallbackPosition]) so
/// distance sorting has something realistic to work with in the simulator.
class MockData {
  MockData._();

  static const double originLat = 12.9716;
  static const double originLng = 77.5946;

  static final List<Shop> shops = [
    Shop(
      id: 'shop_1',
      name: 'Fresh Cut Butchery',
      imageUrl:
          'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=800',
      rating: 4.6,
      ratingCount: 812,
      lat: originLat + 0.006,
      lng: originLng + 0.004,
      address: '12 MG Road, Bengaluru',
      tags: const ['Chicken', 'Mutton', 'Fish', 'Prawn', 'Crab', 'Beef'],
      isOpenNow: true,
      isAvailable: true,
      etaMinutes: 25,
      priceLevel: 2,
      description:
          'Family-run butchery and seafood counter serving Bengaluru since '
          '2010. Halal-certified chicken and mutton, plus fresh fish, '
          'prawn, crab and beef — cut and cleaned daily.',
      phone: '+91 98450 12345',
      businessHours: '7:00 AM – 10:00 PM',
      deliveryRadiusKm: 6,
    ),
  ];

  static final Map<String, List<MenuItem>> menuByShopId = {
    'shop_1': [
      MenuItem(
        id: 'm1_1',
        shopId: 'shop_1',
        name: 'Chicken Curry Cut',
        description: 'Whole chicken, skin-on, cut into 12 curry pieces.',
        imageUrl:
            'https://images.unsplash.com/photo-1610057099431-d73a1c9d2f2f?w=600',
        pricePerUnit: 220,
        unit: '1 kg',
        category: MenuCategory.chicken,
        isAvailable: true,
        isFeatured: true,
        cutOptions: const ['Curry cut', 'Boneless', 'With skin', 'Skinless'],
      ),
      MenuItem(
        id: 'm1_2',
        shopId: 'shop_1',
        name: 'Chicken Breast Boneless',
        description: 'Lean boneless breast fillets, trimmed and cleaned.',
        imageUrl:
            'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=600',
        pricePerUnit: 320,
        unit: '1 kg',
        category: MenuCategory.chicken,
        isAvailable: true,
      ),
      MenuItem(
        id: 'm1_3',
        shopId: 'shop_1',
        name: 'Mutton Curry Cut',
        description: 'Goat meat, bone-in, cut for slow-cook curries.',
        imageUrl:
            'https://images.unsplash.com/photo-1602470520998-f4a52199a3d6?w=600',
        pricePerUnit: 780,
        unit: '1 kg',
        category: MenuCategory.mutton,
        isAvailable: true,
        isFeatured: true,
      ),
      MenuItem(
        id: 'm1_6',
        shopId: 'shop_1',
        name: 'Mutton Chops',
        description: 'Rib chops, bone-in, cut for grilling or curries.',
        imageUrl:
            'https://images.unsplash.com/photo-1600891964092-4316c288032e?w=600',
        pricePerUnit: 840,
        unit: '1 kg',
        category: MenuCategory.mutton,
        isAvailable: true,
      ),
      MenuItem(
        id: 'm1_4',
        shopId: 'shop_1',
        name: 'Tandoori Marinated Chicken',
        description: 'Yogurt & spice marinated, ready to grill.',
        imageUrl:
            'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=600',
        pricePerUnit: 260,
        unit: '500 g',
        category: MenuCategory.chicken,
        isAvailable: false,
      ),
      MenuItem(
        id: 'm1_7',
        shopId: 'shop_1',
        name: 'Pomfret Whole',
        description: 'Silver pomfret, scaled and gutted.',
        imageUrl:
            'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=600',
        pricePerUnit: 480,
        unit: '1 kg',
        category: MenuCategory.fish,
        isAvailable: true,
        isFeatured: true,
      ),
      MenuItem(
        id: 'm1_8',
        shopId: 'shop_1',
        name: 'Mackerel (Bangda)',
        description: 'Fresh mackerel, cleaned and descaled.',
        imageUrl:
            'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=600',
        pricePerUnit: 320,
        unit: '1 kg',
        category: MenuCategory.fish,
        isAvailable: true,
      ),
      MenuItem(
        id: 'm1_9',
        shopId: 'shop_1',
        name: 'Tiger Prawns',
        description: 'Jumbo prawns, deveined and cleaned.',
        imageUrl:
            'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=600',
        pricePerUnit: 650,
        unit: '500 g',
        category: MenuCategory.prawn,
        isAvailable: true,
        isFeatured: true,
      ),
      MenuItem(
        id: 'm1_10',
        shopId: 'shop_1',
        name: 'River Prawns',
        description: 'Freshwater prawns, medium size, shell-on.',
        imageUrl:
            'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=600',
        pricePerUnit: 520,
        unit: '500 g',
        category: MenuCategory.prawn,
        isAvailable: true,
      ),
      MenuItem(
        id: 'm1_11',
        shopId: 'shop_1',
        name: 'Mud Crab',
        description: 'Live-caught mud crab, cleaned and quartered.',
        imageUrl:
            'https://images.unsplash.com/photo-1553659971-f01207815844?w=600',
        pricePerUnit: 780,
        unit: '1 kg',
        category: MenuCategory.crab,
        isAvailable: true,
        isFeatured: true,
      ),
      MenuItem(
        id: 'm1_12',
        shopId: 'shop_1',
        name: 'Blue Swimmer Crab',
        description: 'Whole blue swimmer crab, cleaned.',
        imageUrl:
            'https://images.unsplash.com/photo-1580841129862-bc2a2d113c45?w=600',
        pricePerUnit: 620,
        unit: '1 kg',
        category: MenuCategory.crab,
        isAvailable: true,
      ),
      MenuItem(
        id: 'm1_13',
        shopId: 'shop_1',
        name: 'Beef Boneless',
        description: 'Everyday boneless beef, cut for curries and stews.',
        imageUrl:
            'https://images.unsplash.com/photo-1551028150-64b9f398f678?w=600',
        pricePerUnit: 420,
        unit: '1 kg',
        category: MenuCategory.beef,
        isAvailable: true,
        isFeatured: true,
      ),
      MenuItem(
        id: 'm1_14',
        shopId: 'shop_1',
        name: 'Beef Ribeye Steak',
        description: 'Premium hand-cut ribeye, aged for tenderness.',
        imageUrl:
            'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=600',
        pricePerUnit: 950,
        unit: '500 g',
        category: MenuCategory.beef,
        isAvailable: true,
      ),
    ],
  };

  static final List<Address> addresses = [
    Address(
      id: 'addr_home',
      label: 'Home',
      line1: '221B, Palm Residency',
      line2: '3rd Cross, Indiranagar',
      city: 'Bengaluru',
      pincode: '560038',
      lat: originLat - 0.011,
      lng: originLng + 0.009,
      isDefault: true,
    ),
    Address(
      id: 'addr_work',
      label: 'Work',
      line1: 'WeWork Galaxy, 43 Residency Rd',
      city: 'Bengaluru',
      pincode: '560025',
      lat: originLat + 0.002,
      lng: originLng - 0.003,
    ),
  ];
}
