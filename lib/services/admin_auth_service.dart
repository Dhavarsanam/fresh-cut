import '../core/constants/app_constants.dart';
import '../models/admin_user.dart';
import 'auth_service.dart' show AuthException;

/// Mock admin-portal backend. A real implementation would hit a separate,
/// more tightly-scoped admin endpoint (own session token, no shared cookie
/// with the customer app) — kept as its own service so that swap is a
/// one-file change, same as [AuthService].
abstract class AdminAuthService {
  Future<AdminUser> login({required String email, required String password});
}

class MockAdminAuthService implements AdminAuthService {
  static const demoEmail = 'admin@freshcut.app';
  static const demoPassword = 'admin1234';

  @override
  Future<AdminUser> login({required String email, required String password}) async {
    await Future.delayed(AppConstants.mockNetworkDelay);
    if (email.trim().toLowerCase() != demoEmail || password != demoPassword) {
      throw AuthException('Invalid admin ID or password.');
    }
    return const AdminUser(id: 'admin_1', name: 'Store Admin', email: demoEmail);
  }
}