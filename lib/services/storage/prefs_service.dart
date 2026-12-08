import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

/// Small typed wrapper around shared_preferences for simple boolean/string
/// flags (onboarding seen, session flag, theme choice). Structured data
/// (cart) lives in Hive instead — see [CartStorage].
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PrefsService(prefs);
  }

  bool get hasSeenOnboarding =>
      _prefs.getBool(AppConstants.prefsHasSeenOnboarding) ?? false;
  Future<void> setHasSeenOnboarding(bool value) =>
      _prefs.setBool(AppConstants.prefsHasSeenOnboarding, value);

  bool get isLoggedIn => _prefs.getBool(AppConstants.prefsIsLoggedIn) ?? false;
  Future<void> setIsLoggedIn(bool value) =>
      _prefs.setBool(AppConstants.prefsIsLoggedIn, value);

  // Cached alongside the isLoggedIn flag so the profile screen can restore
  // "who's signed in" on a cold start without a network round-trip. A real
  // backend-backed AuthService would instead re-fetch /me using a stored
  // session token.
  String? get cachedUserId => _prefs.getString(AppConstants.prefsUserId);
  String? get cachedUserName => _prefs.getString(AppConstants.prefsUserName);
  String? get cachedUserEmail => _prefs.getString(AppConstants.prefsUserEmail);
  String? get cachedUserRole => _prefs.getString(AppConstants.prefsUserRole);
  String? get cachedOwnerShopId =>
      _prefs.getString(AppConstants.prefsOwnerShopId);
  String? get cachedUserPhone => _prefs.getString(AppConstants.prefsUserPhone);
  String? get cachedUserPhotoUrl =>
      _prefs.getString(AppConstants.prefsUserPhotoUrl);
  String? get cachedUserGender =>
      _prefs.getString(AppConstants.prefsUserGender);
  String? get cachedUserDateOfBirth =>
      _prefs.getString(AppConstants.prefsUserDateOfBirth);
  bool get cachedUserPhoneVerified =>
      _prefs.getBool(AppConstants.prefsUserPhoneVerified) ?? false;

  Future<void> cacheSession({
    required String id,
    required String name,
    required String email,
    String? role,
    String? ownerShopId,
    String? phone,
    String? photoUrl,
    String? gender,
    String? dateOfBirth,
    bool? isPhoneVerified,
  }) async {
    await _prefs.setString(AppConstants.prefsUserId, id);
    await _prefs.setString(AppConstants.prefsUserName, name);
    await _prefs.setString(AppConstants.prefsUserEmail, email);
    await _setOrRemove(AppConstants.prefsUserRole, role);
    await _setOrRemove(AppConstants.prefsOwnerShopId, ownerShopId);
    await _setOrRemove(AppConstants.prefsUserPhone, phone);
    await _setOrRemove(AppConstants.prefsUserPhotoUrl, photoUrl);
    await _setOrRemove(AppConstants.prefsUserGender, gender);
    await _setOrRemove(AppConstants.prefsUserDateOfBirth, dateOfBirth);
    if (isPhoneVerified != null) {
      await _prefs.setBool(
        AppConstants.prefsUserPhoneVerified,
        isPhoneVerified,
      );
    }
  }

  Future<void> _setOrRemove(String key, String? value) =>
      value != null ? _prefs.setString(key, value) : _prefs.remove(key);

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.prefsUserId);
    await _prefs.remove(AppConstants.prefsUserName);
    await _prefs.remove(AppConstants.prefsUserEmail);
    await _prefs.remove(AppConstants.prefsUserRole);
    await _prefs.remove(AppConstants.prefsOwnerShopId);
    await _prefs.remove(AppConstants.prefsUserPhone);
    await _prefs.remove(AppConstants.prefsUserPhotoUrl);
    await _prefs.remove(AppConstants.prefsUserGender);
    await _prefs.remove(AppConstants.prefsUserDateOfBirth);
    await _prefs.remove(AppConstants.prefsUserPhoneVerified);
  }

  String get themeMode =>
      _prefs.getString(AppConstants.prefsThemeMode) ?? 'light';
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(AppConstants.prefsThemeMode, mode);

  // Kept fully separate from the customer session above — an admin login
  // never touches or overwrites the customer's cached session, and vice
  // versa, so the two can't bleed into each other on a shared device.
  bool get isAdminLoggedIn =>
      _prefs.getBool(AppConstants.prefsIsAdminLoggedIn) ?? false;
  Future<void> setIsAdminLoggedIn(bool value) =>
      _prefs.setBool(AppConstants.prefsIsAdminLoggedIn, value);

  String? get cachedAdminId => _prefs.getString(AppConstants.prefsAdminId);
  String? get cachedAdminName => _prefs.getString(AppConstants.prefsAdminName);
  String? get cachedAdminEmail =>
      _prefs.getString(AppConstants.prefsAdminEmail);

  Future<void> cacheAdminSession({
    required String id,
    required String name,
    required String email,
  }) async {
    await _prefs.setString(AppConstants.prefsAdminId, id);
    await _prefs.setString(AppConstants.prefsAdminName, name);
    await _prefs.setString(AppConstants.prefsAdminEmail, email);
  }

  Future<void> clearAdminSession() async {
    await _prefs.remove(AppConstants.prefsAdminId);
    await _prefs.remove(AppConstants.prefsAdminName);
    await _prefs.remove(AppConstants.prefsAdminEmail);
  }
}
