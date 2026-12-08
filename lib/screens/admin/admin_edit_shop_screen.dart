import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/shop.dart';
import '../../state/admin/admin_shops_provider.dart';
import '../../widgets/primary_button.dart';

/// Staff admin portal — full shop-profile edit. Unlike the owner's own
/// [OwnerShopProfileScreen], this is a staff override: useful for
/// correcting listings on an owner's behalf without waiting on them.
class AdminEditShopScreen extends ConsumerStatefulWidget {
  const AdminEditShopScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<AdminEditShopScreen> createState() => _AdminEditShopScreenState();
}

class _AdminEditShopScreenState extends ConsumerState<AdminEditShopScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _businessHours = TextEditingController();
  final _tags = TextEditingController();
  final _imageUrl = TextEditingController();
  final _etaMinutes = TextEditingController();
  double _deliveryRadiusKm = 5;
  int _priceLevel = 1;
  bool _isOpenNow = true;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _phone.dispose();
    _address.dispose();
    _businessHours.dispose();
    _tags.dispose();
    _imageUrl.dispose();
    _etaMinutes.dispose();
    super.dispose();
  }

  void _prefill(Shop shop) {
    _name.text = shop.name;
    _description.text = shop.description;
    _phone.text = shop.phone;
    _address.text = shop.address;
    _businessHours.text = shop.businessHours;
    _tags.text = shop.tags.join(', ');
    _imageUrl.text = shop.imageUrl;
    _etaMinutes.text = shop.etaMinutes.toString();
    _deliveryRadiusKm = shop.deliveryRadiusKm;
    _priceLevel = shop.priceLevel;
    _isOpenNow = shop.isOpenNow;
  }

  Future<void> _save(Shop current) async {
    setState(() => _saving = true);
    final updated = current.copyWith(
      name: _name.text.trim(),
      address: _address.text.trim(),
      description: _description.text.trim(),
      phone: _phone.text.trim(),
      businessHours: _businessHours.text.trim(),
      deliveryRadiusKm: _deliveryRadiusKm,
      isOpenNow: _isOpenNow,
      tags: _tags.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      imageUrl: _imageUrl.text.trim().isEmpty ? current.imageUrl : _imageUrl.text.trim(),
      priceLevel: _priceLevel,
      etaMinutes: int.tryParse(_etaMinutes.text.trim()) ?? current.etaMinutes,
    );
    await ref.read(adminShopsControllerProvider.notifier).update(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shop profile updated')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(adminShopsControllerProvider);
    final match = shops.where((s) => s.id == widget.shopId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit shop')),
      body: match.isEmpty
          ? const Center(child: Text('Shop not found.'))
          : Builder(
              builder: (context) {
                final shop = match.first;
                if (!_initialized) {
                  _prefill(shop);
                  _initialized = true;
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        color: _isOpenNow ? null : Theme.of(context).colorScheme.errorContainer,
                        child: SwitchListTile(
                          title: const Text('Shop is open for orders'),
                          subtitle: Text(
                            _isOpenNow
                                ? 'Customers can place orders now'
                                : 'Temporarily closed — hidden from new orders',
                          ),
                          value: _isOpenNow,
                          onChanged: (v) => setState(() => _isOpenNow = v),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Shop name'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _description,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Description'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(labelText: 'Contact phone'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _address,
                        decoration: const InputDecoration(labelText: 'Address'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _businessHours,
                        decoration: const InputDecoration(
                          labelText: 'Business hours',
                          hintText: 'e.g. 9:00 AM – 9:00 PM',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _tags,
                        decoration: const InputDecoration(
                          labelText: 'Tags, comma-separated',
                          hintText: 'Chicken, Mutton, Halal',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _imageUrl,
                        decoration: const InputDecoration(labelText: 'Cover image URL'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _etaMinutes,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Typical delivery ETA (minutes)',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Price level',
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          for (final level in [1, 2, 3])
                            ChoiceChip(
                              label: Text('₹' * level),
                              selected: _priceLevel == level,
                              onSelected: (_) => setState(() => _priceLevel = level),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Delivery radius · ${_deliveryRadiusKm.toStringAsFixed(0)} km',
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Slider(
                        value: _deliveryRadiusKm,
                        min: 1,
                        max: 15,
                        divisions: 14,
                        label: '${_deliveryRadiusKm.toStringAsFixed(0)} km',
                        onChanged: (v) => setState(() => _deliveryRadiusKm = v),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: 'Save changes',
                        isLoading: _saving,
                        onPressed: () => _save(shop),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
