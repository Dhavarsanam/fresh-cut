// Basic smoke test: the app boots to the splash screen without throwing.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fresh_cut/app.dart';
import 'package:fresh_cut/services/storage/prefs_service.dart';
import 'package:fresh_cut/state/service_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots and shows the splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefsService = await PrefsService.create();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsServiceProvider.overrideWithValue(prefsService)],
        child: const FreshCutApp(),
      ),
    );

    expect(find.text('FreshCut'), findsOneWidget);

    // Flush the splash screen's auto-navigate timer so no timer is left
    // pending when the test tears down.
    await tester.pump(const Duration(milliseconds: 1500));
  });
}
