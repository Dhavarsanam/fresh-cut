import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../state/theme_provider.dart';
import '../../widgets/developer_credit.dart';
import '../../widgets/section_header.dart';

/// Screen 10 — Settings / preferences. Theme mode, notification toggles,
/// units, and app info.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionHeader(title: 'Appearance'),
          Card(
            child: SwitchListTile(
              secondary: Icon(themeMode == ThemeMode.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
              title: const Text('Dark mode'),
              subtitle: const Text('Light is the default look'),
              value: themeMode == ThemeMode.dark,
              onChanged: (v) => ref.read(themeModeProvider.notifier).setDark(v),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Notifications'),
          Card(
            child: Column(
              children: [
                SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Order status updates')),
                const Divider(height: 1),
                SwitchListTile(value: false, onChanged: (_) {}, title: const Text('Promotions & offers')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Preferences'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.straighten_outlined),
                  title: const Text('Units'),
                  trailing: const Text('Metric (kg, g)'),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Language'),
                  trailing: const Text('English'),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'About'),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('FreshCut'),
                  subtitle: Text('Version 1.0.0'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.code_rounded),
                  title: DeveloperCredit(alignment: MainAxisAlignment.start, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
