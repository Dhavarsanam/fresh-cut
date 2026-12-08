import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_user.dart';
import '../services/admin_auth_service.dart';
import '../services/auth_service.dart' show AuthException;
import 'service_providers.dart';

class AdminAuthState {
  const AdminAuthState({this.admin, this.isLoading = false, this.error});
  final AdminUser? admin;
  final bool isLoading;
  final String? error;

  bool get isAuthenticated => admin != null;

  AdminAuthState copyWith({AdminUser? admin, bool? isLoading, String? error}) => AdminAuthState(
    admin: admin ?? this.admin,
    isLoading: isLoading ?? false,
    error: error,
  );
}

/// Fully separate from [AuthController] — a signed-in admin and a
/// signed-in customer can coexist (or neither can), each tracked by its
/// own state notifier and its own cached session in [PrefsService].
class AdminAuthController extends StateNotifier<AdminAuthState> {
  AdminAuthController(this._service, this._prefsRef) : super(const AdminAuthState()) {
    _hydrateFromCache();
  }

  final AdminAuthService _service;
  final Ref _prefsRef;

  void _hydrateFromCache() {
    final prefs = _prefsRef.read(prefsServiceProvider);
    final id = prefs.cachedAdminId;
    final name = prefs.cachedAdminName;
    final email = prefs.cachedAdminEmail;
    if (prefs.isAdminLoggedIn && id != null && name != null && email != null) {
      state = AdminAuthState(admin: AdminUser(id: id, name: name, email: email));
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final admin = await _service.login(email: email, password: password);
      final prefs = _prefsRef.read(prefsServiceProvider);
      await prefs.setIsAdminLoggedIn(true);
      await prefs.cacheAdminSession(id: admin.id, name: admin.name, email: admin.email);
      state = AdminAuthState(admin: admin);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = _prefsRef.read(prefsServiceProvider);
    await prefs.setIsAdminLoggedIn(false);
    await prefs.clearAdminSession();
    state = const AdminAuthState();
  }
}

final adminAuthControllerProvider = StateNotifierProvider<AdminAuthController, AdminAuthState>((ref) {
  return AdminAuthController(ref.watch(adminAuthServiceProvider), ref);
});