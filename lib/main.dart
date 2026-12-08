import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'services/storage/cart_storage.dart';
import 'services/storage/prefs_service.dart';
import 'state/service_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefsService = await PrefsService.create();
  await CartStorage.init();

  runApp(
    ProviderScope(
      overrides: [
        prefsServiceProvider.overrideWithValue(prefsService),
      ],
      child: const FreshCutApp(),
    ),
  );
}
//////