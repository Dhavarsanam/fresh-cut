import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/map_tiles.dart';
import '../../core/theme/app_theme.dart';
import '../../models/address.dart';
import '../../services/location_service.dart';
import '../../state/address_provider.dart';
import '../../state/location_provider.dart';
import '../../state/service_providers.dart';
import '../../widgets/primary_button.dart';

/// Screen — Add a new delivery address. Open-source OSM map (no API key)
/// with a tap-to-drop-pin picker, plus a manual form for the rest of the
/// address details. Pairs with the map on [_ShopMapView] and the tracking
/// map on OrderTrackingScreen, all backed by `flutter_map`.
class AddAddressScreen extends ConsumerStatefulWidget {
  const AddAddressScreen({super.key});

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mapController = MapController();
  final _labelController = TextEditingController(text: 'Home');
  final _line1Controller = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  late LatLng _picked;
  bool _isDefault = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final locationState = ref.read(locationControllerProvider);
    _picked = locationState is LocationGranted
        ? LatLng(locationState.lat, locationState.lng)
        : const LatLng(
            LocationService.fallbackLat,
            LocationService.fallbackLng,
          );
  }

  @override
  void dispose() {
    _mapController.dispose();
    _labelController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final service = ref.read(locationServiceProvider);
    try {
      final permission = await service.ensurePermission();
      if (permission != LocationPermissionResult.granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission needed to auto-locate you.'),
          ),
        );
        return;
      }
      final pos = await service.getCurrentPosition();
      final target = LatLng(pos.latitude, pos.longitude);
      setState(() => _picked = target);
      _mapController.move(target, 16);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Couldn't fetch your location. Try tapping the map instead.",
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final address = Address(
      id: const Uuid().v4(),
      label: _labelController.text.trim(),
      line1: _line1Controller.text.trim(),
      line2: _line2Controller.text.trim().isEmpty
          ? null
          : _line2Controller.text.trim(),
      city: _cityController.text.trim(),
      pincode: _pincodeController.text.trim(),
      lat: _picked.latitude,
      lng: _picked.longitude,
      isDefault: _isDefault,
    );
    final notifier = ref.read(addressControllerProvider.notifier);
    notifier.add(address);
    if (_isDefault) notifier.setDefault(address.id);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add new address'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Skip')),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _picked,
                    initialZoom: 15,
                    onTap: (_, point) => setState(() => _picked = point),
                  ),
                  children: [
                    OpenMapTiles.layer(context),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _picked,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: Icon(
                            Icons.location_on,
                            size: 44,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                    OpenMapTiles.attributionWidget,
                  ],
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Material(
                    color: theme.colorScheme.surface,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _locating ? null : _useCurrentLocation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _locating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                    ),
                                  )
                                : Icon(
                                    Icons.my_location,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                            const SizedBox(width: 8),
                            const Text('Use my current location'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.sm,
                  top: AppSpacing.sm,
                  child: _ZoomControls(controller: _mapController),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(
                    'Tap the map to drop the pin on your exact location, then fill in the rest.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _labelController,
                    decoration: const InputDecoration(
                      labelText: 'Label (e.g. Home, Work)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _line1Controller,
                    decoration: const InputDecoration(
                      labelText: 'Address line 1',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _line2Controller,
                    decoration: const InputDecoration(
                      labelText: 'Address line 2 (optional)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(labelText: 'City'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeController,
                          decoration: const InputDecoration(
                            labelText: 'Pincode',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isDefault,
                    onChanged: (v) => setState(() => _isDefault = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Set as default address'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrimaryButton(
                    label: 'Save address',
                    icon: Icons.check,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({required this.controller});
  final MapController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ZoomButton(
          icon: Icons.add,
          onTap: () => controller.move(
            controller.camera.center,
            controller.camera.zoom + 1,
          ),
        ),
        const SizedBox(height: 6),
        _ZoomButton(
          icon: Icons.remove,
          onTap: () => controller.move(
            controller.camera.center,
            controller.camera.zoom - 1,
          ),
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

