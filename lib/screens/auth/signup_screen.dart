import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/auth_provider.dart';
import '../../state/service_providers.dart';
import '../../widgets/primary_button.dart';

const _genders = ['Female', 'Male', 'Other', 'Prefer not to say'];

/// Screen 3b — Sign up. Collects the full account profile (contact,
/// password, demographics, photo) up front, then an OTP verification step
/// via [_OtpSheet]. Signing up authenticates immediately, so the router
/// redirects to Home as soon as that succeeds — HomeShell then offers to
/// add a first delivery address (see `justCompletedSignupProvider`).
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _photoUrlController = TextEditingController();

  String? _gender;
  DateTime? _dateOfBirth;
  bool _agreedToTerms = false;
  bool _showTermsError = false;

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _showTermsDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Terms of Service & Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'By creating an account you agree to FreshCut\'s Terms of '
            'Service and Privacy Policy. Your account, order and delivery '
            'details are used to fulfil your orders and are shared only with '
            'the shop you order from. We never sell your data, and you can '
            'delete your account at any time from Profile.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.privacy);
            },
            child: const Text('Read privacy policy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState!.validate();
    if (!_agreedToTerms) setState(() => _showTermsError = true);
    if (!formOk || !_agreedToTerms) return;

    // Captured up front: the router redirects away from /signup to Home the
    // moment signUp() below authenticates the user — often before the OTP
    // sheet even finishes — which disposes this screen mid-flow. These
    // don't depend on a live BuildContext, so they stay safe to use after
    // that happens (unlike context/Navigator calls, guarded by `mounted`).
    final controller = ref.read(authControllerProvider.notifier);
    final authService = ref.read(authServiceProvider);
    final justSignedUpNotifier = ref.read(justCompletedSignupProvider.notifier);

    final ok = await controller.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      photoUrl: _photoUrlController.text.trim().isEmpty
          ? null
          : _photoUrlController.text.trim(),
      gender: _gender,
      dateOfBirth: _dateOfBirth,
    );
    if (!ok) return;

    await authService.sendOtp(_phoneController.text.trim());
    if (mounted) {
      final verified = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _OtpSheet(phone: _phoneController.text.trim()),
      );
      if (verified == true) {
        await controller.markPhoneVerified();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mobile number verified')),
          );
        }
      }
    }

    // HomeShell (already showing behind the OTP sheet by now) picks this up
    // and offers to add a first delivery address.
    justSignedUpNotifier.state = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create your account',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A few details so we can personalize your orders and deliveries.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: scheme.outline),
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: AnimatedBuilder(
                    animation: _photoUrlController,
                    builder: (context, _) {
                      final url = _photoUrlController.text.trim();
                      return CircleAvatar(
                        radius: 40,
                        backgroundColor: scheme.primaryContainer,
                        backgroundImage: url.isEmpty ? null : NetworkImage(url),
                        onBackgroundImageError: url.isEmpty ? null : (_, __) {},
                        child: url.isEmpty
                            ? Icon(
                                Icons.person_outline,
                                size: 36,
                                color: scheme.onPrimaryContainer,
                              )
                            : null,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _photoUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Profile photo URL (optional)',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel('Basic details'),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Enter a valid mobile number'
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel('Security'),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'At least 6 characters'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (v) => (v != _passwordController.text)
                      ? 'Passwords don\'t match'
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel('About you (optional)'),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc_outlined),
                  ),
                  items: [
                    for (final g in _genders)
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: AppSpacing.md),
                InkWell(
                  onTap: _pickDateOfBirth,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of birth',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                    child: Text(
                      _dateOfBirth == null
                          ? 'Select a date'
                          : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}',
                      style: _dateOfBirth == null
                          ? TextStyle(color: scheme.outline)
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreedToTerms,
                  onChanged: (v) => setState(() {
                    _agreedToTerms = v ?? false;
                    _showTermsError = false;
                  }),
                  title: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('I agree to the '),
                      GestureDetector(
                        onTap: _showTermsDialog,
                        child: Text(
                          'Terms of Service & Privacy Policy',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showTermsError)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.sm),
                    child: Text(
                      'You must accept the terms to continue',
                      style: TextStyle(color: scheme.error, fontSize: 12),
                    ),
                  ),
                if (authState.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(authState.error!, style: TextStyle(color: scheme.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Create account',
                  isLoading: authState.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}

class _OtpSheet extends ConsumerStatefulWidget {
  const _OtpSheet({required this.phone});
  final String phone;

  @override
  ConsumerState<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends ConsumerState<_OtpSheet> {
  final _codeController = TextEditingController();
  bool _verifying = false;
  String? _error;

  Future<void> _verify() async {
    setState(() => _verifying = true);
    final ok = await ref
        .read(authServiceProvider)
        .verifyOtp(widget.phone, _codeController.text.trim());
    if (!mounted) return;
    setState(() => _verifying = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = 'Incorrect code. Try 1234 for this demo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verify ${widget.phone}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Enter the 4-digit code we sent via SMS.'),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: 'OTP code',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Verify',
            isLoading: _verifying,
            onPressed: _verify,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Skip for now'),
          ),
        ],
      ),
    );
  }
}
