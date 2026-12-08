import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/mock/mock_data.dart';
import '../models/address.dart';

/// In-memory address book seeded from mock data. A real implementation
/// would persist this via the same API layer used for orders/shops.
class AddressController extends StateNotifier<List<Address>> {
  AddressController() : super(List.of(MockData.addresses));

  void add(Address address) => state = [...state, address];

  void remove(String id) => state = state.where((a) => a.id != id).toList();

  void setDefault(String id) {
    state = [
      for (final a in state) a.copyWith(isDefault: a.id == id),
    ];
  }
}

final addressControllerProvider = StateNotifierProvider<AddressController, List<Address>>((ref) {
  return AddressController();
});

final selectedAddressIdProvider = StateProvider<String?>((ref) {
  final addresses = ref.watch(addressControllerProvider);
  final defaultAddress = addresses.where((a) => a.isDefault).toList();
  return defaultAddress.isNotEmpty ? defaultAddress.first.id : (addresses.isNotEmpty ? addresses.first.id : null);
});
