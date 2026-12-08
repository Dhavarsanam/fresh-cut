import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'service_providers.dart';

class AuthState {
  const AuthState({this.user, this.isLoading = false, this.error});
  final AppUser? user;
  final bool isLoading;
  final String? error;

  bool get isAuthenticated => user != null;

  AuthState copyWith({AppUser? user, bool? isLoading, String? error}) =>
      AuthState(
        user: user ?? this.user,
        isLoading: isLoading ?? false,
        error: error,
      );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._service, this._prefsRef) : super(const AuthState()) {
    _hydrateFromCache();
  }

  final AuthService _service;
  final Ref _prefsRef;

  /// On a cold start where `isLoggedIn` was persisted true, restore the
  /// last-known user from the cache so screens like Profile don't briefly
  /// (or permanently) show "Guest" until a real re-login. A backend-backed
  /// AuthService would instead re-fetch /me using a stored session token.
  void _hydrateFromCache() {
    final prefs = _prefsRef.read(prefsServiceProvider);
    final id = prefs.cachedUserId;
    final name = prefs.cachedUserName;
    final email = prefs.cachedUserEmail;
    if (prefs.isLoggedIn && id != null && name != null && email != null) {
      state = AuthState(
        user: AppUser(
          id: id,
          name: name,
          email: email,
          role: prefs.cachedUserRole == 'owner'
              ? UserRole.owner
              : UserRole.customer,
          ownerShopId: prefs.cachedOwnerShopId,
          phone: prefs.cachedUserPhone,
          photoUrl: prefs.cachedUserPhotoUrl,
          gender: prefs.cachedUserGender,
          dateOfBirth: prefs.cachedUserDateOfBirth != null
              ? DateTime.tryParse(prefs.cachedUserDateOfBirth!)
              : null,
          isPhoneVerified: prefs.cachedUserPhoneVerified,
        ),
      );
    }
  }

  Future<void> _persist(AppUser user) async {
    final prefs = _prefsRef.read(prefsServiceProvider);
    await prefs.cacheSession(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role.name,
      ownerShopId: user.ownerShopId,
      phone: user.phone,
      photoUrl: user.photoUrl,
      gender: user.gender,
      dateOfBirth: user.dateOfBirth?.toIso8601String(),
      isPhoneVerified: user.isPhoneVerified,
    );
  }

  Future<bool> login(
    String email,
    String password, {
    bool asOwner = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _service.login(
        email: email,
        password: password,
        asOwner: asOwner,
      );
      final prefs = _prefsRef.read(prefsServiceProvider);
      await prefs.setIsLoggedIn(true);
      await _persist(user);
      state = AuthState(user: user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? photoUrl,
    String? gender,
    DateTime? dateOfBirth,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _service.signUp(
        name: name,
        email: email,
        password: password,
        phone: phone,
        photoUrl: photoUrl,
        gender: gender,
        dateOfBirth: dateOfBirth,
      );
      final prefs = _prefsRef.read(prefsServiceProvider);
      await prefs.setIsLoggedIn(true);
      await _persist(user);
      state = AuthState(user: user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    }
  }

  /// Marks the signed-in user's phone as OTP-verified (see [SignupScreen]'s
  /// post-signup OTP sheet).
  Future<void> markPhoneVerified() async {
    final user = state.user;
    if (user == null || user.isPhoneVerified) return;
    final updated = user.copyWith(isPhoneVerified: true);
    state = AuthState(user: updated);
    await _persist(updated);
  }

  /// Deletes the account on the server, then wipes the user's data stored on
  /// this device (session) and signs out. The caller clears the cart.
  Future<bool> deleteAccount() async {
    final user = state.user;
    if (user == null) return false;
    state = AuthState(user: user, isLoading: true);
    try {
      await _service.deleteAccount(user.id);
    } on AuthException catch (e) {
      state = AuthState(user: user, error: e.message);
      return false;
    }
    await logout();
    return true;
  }

  Future<void> logout() async {
    final prefs = _prefsRef.read(prefsServiceProvider);
    await prefs.setIsLoggedIn(false);
    await prefs.clearSession();
    state = const AuthState();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(ref.watch(authServiceProvider), ref);
  },
);

/// Flips true right after a fresh sign-up finishes (including the OTP
/// step). [HomeShell] listens for this to offer adding a first delivery
/// address, then resets it — a plain provider survives even though the
/// signup screen itself is gone by then (the router redirects to Home the
/// instant sign-up authenticates the user, before the OTP sheet closes).
final justCompletedSignupProvider = StateProvider<bool>((ref) => false);
