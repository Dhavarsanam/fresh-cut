import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/developer_credit.dart';

/// In-app privacy policy. Google Play requires a privacy policy for apps that
/// handle personal or sensitive data (account details, phone, precise
/// location). Keep this text in sync with docs/privacy-policy.html, which is
/// the public URL entered in Play Console.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <(String, String)>[
    (
      'Who we are',
      '${AppConstants.appName} is a meat and seafood delivery app developed by '
          '${AppConstants.developerName}. This policy explains what personal data the app '
          'collects, why, and the choices you have.',
    ),
    (
      'Data we collect',
      '• Account details: name, email address, phone number, and optionally gender, '
          'date of birth and a profile photo link that you enter when signing up.\n'
          '• Delivery addresses you save, including the map pin location.\n'
          '• Precise and approximate device location, only while you use the app and only '
          'after you grant permission, to show nearby shops and set delivery addresses.\n'
          '• Orders you place: items, amounts, delivery address, payment method chosen and '
          'order status.\n'
          '• App preferences such as light/dark theme.',
    ),
    (
      'How we use it',
      'To create and secure your account, show shops near you, take and deliver your '
          'orders, let you track deliveries, and provide customer support. We do not use '
          'your data for advertising and we do not sell it.',
    ),
    (
      'Sharing',
      'Order details and your delivery address are shared with the shop you order from '
          'so it can prepare and deliver the order. Map images are loaded from '
          'OpenStreetMap tile servers, which receive your device\'s IP address and the '
          'map area being viewed. We do not share your data with anyone else except '
          'where required by law.',
    ),
    (
      'Storage and security',
      'Your session, cart and preferences are stored on your device. Data sent to our '
          'servers travels over encrypted (HTTPS) connections.',
    ),
    (
      'Location permission',
      'Location is optional. If you deny it the app works with an approximate area and '
          'you can still place orders. The app never collects location in the background.',
    ),
    (
      'Deleting your account',
      'You can delete your account at any time from Profile → Delete account. This '
          'permanently deletes your profile, saved addresses and order history and signs '
          'you out. You can also request deletion by emailing ${AppConstants.supportEmail}; '
          'we complete requests within 30 days. Records we must keep by law (such as tax '
          'invoices) are retained only for the period the law requires.',
    ),
    (
      'Children',
      '${AppConstants.appName} is not directed at children under 13 and we do not '
          'knowingly collect their data.',
    ),
    (
      'Changes and contact',
      'We will update this page if the policy changes. Questions or requests: '
          '${AppConstants.supportEmail}.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            'Effective ${AppConstants.privacyPolicyEffectiveDate}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          for (final (title, body) in _sections) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          ],
          const SizedBox(height: AppSpacing.xl),
          const DeveloperCredit(),
        ],
      ),
    );
  }
}
