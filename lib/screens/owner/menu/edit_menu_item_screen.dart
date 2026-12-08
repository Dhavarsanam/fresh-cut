import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/menu_item.dart';
import '../../../state/owner/owner_menu_provider.dart';
import '../../../state/owner/owner_shop_provider.dart';
import '../../../widgets/primary_button.dart';

/// Admin panel — add or edit a single menu item. [itemId] is null when
/// adding a new item, otherwise the existing item (already loaded by
/// [ownerMenuControllerProvider]) is looked up and used to prefill the form.
class EditMenuItemScreen extends ConsumerStatefulWidget {
  const EditMenuItemScreen({super.key, required this.itemId});
  final String? itemId;

  @override
  ConsumerState<EditMenuItemScreen> createState() => _EditMenuItemScreenState();
}

class _EditMenuItemScreenState extends ConsumerState<EditMenuItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _unit = TextEditingController(text: '1 kg');
  final _imageUrl = TextEditingController();
  final _cutOptions = TextEditingController();
  MenuCategory _category = MenuCategory.chicken;
  bool _isAvailable = true;
  bool _isFeatured = false;
  bool _isFresh = true;
  bool _initialized = false;
  bool _saving = false;

  bool get _isNew => widget.itemId == null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _unit.dispose();
    _imageUrl.dispose();
    _cutOptions.dispose();
    super.dispose();
  }

  void _prefill(MenuItem item) {
    _name.text = item.name;
    _description.text = item.description;
    _price.text = item.pricePerUnit.toStringAsFixed(0);
    _unit.text = item.unit;
    _imageUrl.text = item.imageUrl;
    _cutOptions.text = item.cutOptions.join(', ');
    _category = item.category;
    _isAvailable = item.isAvailable;
    _isFeatured = item.isFeatured;
    _isFresh = item.isFresh;
  }

  Future<void> _save(String shopId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final item = MenuItem(
      id: widget.itemId ?? const Uuid().v4().substring(0, 8),
      shopId: shopId,
      name: _name.text.trim(),
      description: _description.text.trim(),
      imageUrl: _imageUrl.text.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=600'
          : _imageUrl.text.trim(),
      pricePerUnit: double.tryParse(_price.text.trim()) ?? 0,
      unit: _unit.text.trim(),
      category: _category,
      isAvailable: _isAvailable,
      isFeatured: _isFeatured,
      isFresh: _isFresh,
      cutOptions: _cutOptions.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
    );
    final controller = ref.read(ownerMenuControllerProvider(shopId).notifier);
    if (_isNew) {
      await controller.addItem(item);
    } else {
      await controller.updateItem(item);
    }
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final shopId = ref.watch(ownerShopIdProvider);
    if (shopId == null) return const Scaffold(body: SizedBox.shrink());

    if (!_isNew && !_initialized) {
      final menuAsync = ref.watch(ownerMenuControllerProvider(shopId));
      final item = menuAsync.value?.where((m) => m.id == widget.itemId).toList();
      if (item != null && item.isNotEmpty) {
        _prefill(item.first);
        _initialized = true;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Add menu item' : 'Edit menu item')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Item name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _price,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Price (₹)', prefixText: '₹ '),
                        validator: (v) =>
                            (v == null || double.tryParse(v.trim()) == null) ? 'Enter a number' : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _unit,
                        decoration: const InputDecoration(labelText: 'Unit (e.g. 1 kg)'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<MenuCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in MenuCategory.values) DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _imageUrl,
                  decoration: const InputDecoration(labelText: 'Image URL (optional)'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _cutOptions,
                  decoration: const InputDecoration(labelText: 'Cut options, comma-separated (optional)'),
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('In stock'),
                  value: _isAvailable,
                  onChanged: (v) => setState(() => _isAvailable = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Featured'),
                  value: _isFeatured,
                  onChanged: (v) => setState(() => _isFeatured = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fresh (vs. frozen)'),
                  value: _isFresh,
                  onChanged: (v) => setState(() => _isFresh = v),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: _isNew ? 'Add item' : 'Save changes',
                  isLoading: _saving,
                  onPressed: () => _save(shopId),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
