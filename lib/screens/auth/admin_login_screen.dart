import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../state/admin_auth_provider.dart';

/// Admin portal login — reachable only by swiping right from the customer
/// [LoginScreen] (see AuthLandingScreen). Deliberately styled apart from
/// the rest of the app (dark, gold accent) so it's unmistakably a
/// different, staff-only surface rather than another customer screen.
class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  static const _gold = Color(0xFFD4A94E);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'admin@freshcut.app');
  final _passwordController = TextEditingController(text: 'admin1234');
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
        .read(adminAuthControllerProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);
    if (ok && mounted) context.go(AppRoutes.adminDashboard);
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white60),
    prefixIcon: Icon(icon, color: _gold),
    enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
    focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: _gold, width: 2)),
  );

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminAuthControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF14161A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: _gold.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.admin_panel_settings, color: _gold, size: 30),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Admin Portal',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Staff-only access to manage shops and orders.',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoration('Admin ID', Icons.badge_outlined),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid admin ID' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoration('Password', Icons.lock_outline).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: Colors.white60,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 4) ? 'Password too short' : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (adminState.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(adminState.error!, style: const TextStyle(color: Color(0xFFEF5350))),
                ],
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: adminState.isLoading ? null : _submit,
                    child: adminState.isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.black),
                    )
                        : const Text('Admin log in', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, size: 14, color: Colors.white38),
                      SizedBox(width: 6),
                      Text('Swipe right to go back to customer login', style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}