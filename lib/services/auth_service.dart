import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Mock auth backend. A real implementation would call your identity
/// provider (Firebase Auth, Cognito, custom API) and return a session token.
abstract class AuthService {
  /// [asOwner] distinguishes which login surface the credentials came from
  /// (the customer Login screen vs. the separate admin Login screen) — a
  /// real backend would instead return the role/shopId itself and this flag
  /// would go away.
  Future<AppUser> login({
    required String email,
    required String password,
    bool asOwner = false,
  });
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? photoUrl,
    String? gender,
    DateTime? dateOfBirth,
  });
  Future<void> sendOtp(String phone);
  Future<bool> verifyOtp(String phone, String code);

  /// Permanently deletes the user's account and personal data on the
  /// server. Google Play requires this for any app that lets users sign up.
  Future<void> deleteAccount(String userId);
}

class MockAuthService implements AuthService {
  @override
  Future<AppUser> login({
    required String email,
    required String password,
    bool asOwner = false,
  }) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    if (password.length < 4) {
      throw AuthException('Incorrect email or password.');
    }
    if (asOwner) {
      // Demo-only: every admin-login account maps to the single seeded shop.
      return AppUser(
        id: 'owner_1',
        name: '${email.split('@').first} (Owner)',
        email: email,
        role: UserRole.owner,
        ownerShopId: 'shop_1',
      );
    }
    return AppUser(id: 'user_1', name: email.split('@').first, email: email);
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? photoUrl,
    String? gender,
    DateTime? dateOfBirth,
  }) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    return AppUser(
      id: 'user_1',
      name: name,
      email: email,
      phone: phone,
      photoUrl: photoUrl,
      gender: gender,
      dateOfBirth: dateOfBirth,
    );
  }

  @override
  Future<void> sendOtp(String phone) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<bool> verifyOtp(String phone, String code) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return code == '1234'; // demo-only fixed code
  }

  @override
  Future<void> deleteAccount(String userId) async {
    // A real backend would DELETE /users/{id} and erase the user's orders,
    // addresses and profile. The mock keeps no server-side data to remove.
    await Future.delayed(AppConstants.mockNetworkDelay);
  }
}
