import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/auth_provider.dart';
import '../../widgets/premium/motion.dart';
import '../../widgets/premium/surfaces.dart';
import '../../widgets/premium/tilt_3d.dart';
import '../../widgets/primary_button.dart';

/// Screen 3 — Login. Email + password against the mock AuthService.
/// Phone/OTP verification is offered as an optional secondary path (stub).
/// Brand aurora behind a floating form card that rises in on entry.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'demo@freshcut.app');
  final _passwordController = TextEditingController(text: 'demo1234');
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.ink,
      body: AuroraBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xl + AppSpacing.md),
                  Entrance(
                    child: Tilt3D(
                      idle: true,
                      maxTilt: 0.25,
                      borderRadius: AppRadii.lg,
                      child: GlassPanel(
                        padding: const EdgeInsets.all(10),
                        tint: Colors.white.withValues(alpha: 0.12),
                        borderColor: Colors.white.withValues(alpha: 0.2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Image.asset('assets/logo.png', width: 52, height: 52, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Entrance(
                    index: 1,
                    child: Text('Welcome back', style: theme.textTheme.displaySmall?.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Entrance(
                    index: 2,
                    child: Text(
                      'Log in to order fresh cuts from shops near you.',
                      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.72)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Entrance(
                    index: 3,
                    child: PremiumCard(
                      borderRadius: AppRadii.xl,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
                            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: AnimatedSwitcher(
                                  duration: AppMotion.fast,
                                  transitionBuilder: (c, a) => RotationTransition(
                                    turns: Tween(begin: 0.75, end: 1.0).animate(a),
                                    child: FadeTransition(opacity: a, child: c),
                                  ),
                                  child: Icon(
                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    key: ValueKey(_obscure),
                                  ),
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 4) ? 'Password too short' : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          AnimatedSize(
                            duration: AppMotion.medium,
                            curve: AppMotion.emphasized,
                            child: authState.error == null
                                ? const SizedBox(width: double.infinity)
                                : Padding(
                                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                                    child: Text(authState.error!, style: TextStyle(color: theme.colorScheme.error)),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(label: 'Log in', isLoading: authState.isLoading, onPressed: _submit),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton.icon(
                            onPressed: () {}, // Stub: phone OTP flow shares AuthService.sendOtp/verifyOtp
                            icon: const Icon(Icons.sms_outlined, size: 18),
                            label: const Text('Continue with mobile OTP instead'),
                          ),
                          const Divider(height: AppSpacing.lg),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.signup),
                            child: Text.rich(
                              TextSpan(
                                text: "Don't have an account? ",
                                style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                                children: [
                                  TextSpan(text: 'Sign up', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Swipe left for admin login',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward, size: 14, color: Colors.white54),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
