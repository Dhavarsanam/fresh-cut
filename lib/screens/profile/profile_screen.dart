import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/address_provider.dart';
import '../../state/auth_provider.dart';
import '../../state/cart_provider.dart';
import '../../state/order_provider.dart';
import '../../widgets/section_header.dart';

/// Screen 9 — User profile and addresses.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final addresses = ref.watch(addressControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        // Bottom inset keeps the last rows clear of the floating nav bar.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundImage: (user?.photoUrl?.isNotEmpty ?? false)
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                onBackgroundImageError: (user?.photoUrl?.isNotEmpty ?? false)
                    ? (_, __) {}
                    : null,
                child: (user?.photoUrl?.isNotEmpty ?? false)
                    ? null
                    : Text(
                        (user?.name.isNotEmpty == true ? user!.name[0] : '?')
                            .toUpperCase(),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (user?.phone?.isNotEmpty ?? false)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            user!.phone!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            user.isPhoneVerified
                                ? Icons.verified
                                : Icons.error_outline,
                            size: 14,
                            color: user.isPhoneVerified
                                ? AppTheme.success
                                : Theme.of(context).colorScheme.outline,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(
            title: 'Saved addresses',
            trailing: TextButton(
              onPressed: () {},
              child: const Text('Add new'),
            ),
          ),
          ...addresses.map(
            (a) => Card(
              child: ListTile(
                leading: Icon(
                  a.label == 'Home' ? Icons.home_outlined : Icons.work_outline,
                ),
                title: Text(
                  a.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(a.formatted),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'default')
                      ref
                          .read(addressControllerProvider.notifier)
                          .setDefault(a.id);
                    if (v == 'remove')
                      ref.read(addressControllerProvider.notifier).remove(a.id);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'default',
                      child: Text('Set as default'),
                    ),
                    const PopupMenuItem(value: 'remove', child: Text('Remove')),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Account'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help & support'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.privacy),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Log out',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Google Play requires apps with sign-up to offer in-app account
          // deletion. Kept visually separate so it isn't tapped by mistake.
          Card(
            child: ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
              title: Text('Delete account', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              subtitle: const Text('Permanently remove your account and data'),
              onTap: () => _confirmDeleteAccount(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: Theme.of(dialogContext).colorScheme.error),
        title: const Text('Delete your account?'),
        content: const Text(
          'This permanently deletes your profile, saved addresses and order history. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(dialogContext).colorScheme.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final deleted = await ref.read(authControllerProvider.notifier).deleteAccount();
    if (!context.mounted) return;
    if (!deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete your account. Please try again.')),
      );
      return;
    }
    // Wipe the remaining on-device data tied to the deleted account.
    ref.read(cartProvider.notifier).clear();
    ref.invalidate(addressControllerProvider);
    ref.invalidate(ordersControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your account has been deleted.')),
    );
    context.go(AppRoutes.login);
  }
}
