class AppConstants {
  AppConstants._();

  static const String appName = 'FreshCut';
  static const String developerCreditPrefix = 'Developed by';
  static const String developerName = 'D²';
  static const String developerCredit = '$developerCreditPrefix $developerName';

  // Store-listing / privacy details. REPLACE supportEmail with the real,
  // monitored support address before publishing — it is shown in the app,
  // in the privacy policy and must match the Play Console contact email.
  static const String supportEmail = 'support@your-domain.com';
  static const String privacyPolicyEffectiveDate = '4 December 2026';

  // Persistence keys
  static const String prefsHasSeenOnboarding = 'has_seen_onboarding';
  static const String prefsIsLoggedIn = 'is_logged_in';
  static const String prefsUserId = 'cached_user_id';
  static const String prefsUserName = 'cached_user_name';
  static const String prefsUserEmail = 'cached_user_email';
  static const String prefsUserRole = 'cached_user_role';
  static const String prefsOwnerShopId = 'cached_owner_shop_id';
  static const String prefsUserPhone = 'cached_user_phone';
  static const String prefsUserPhotoUrl = 'cached_user_photo_url';
  static const String prefsUserGender = 'cached_user_gender';
  static const String prefsUserDateOfBirth = 'cached_user_date_of_birth';
  static const String prefsUserPhoneVerified = 'cached_user_phone_verified';
  static const String prefsThemeMode = 'theme_mode';
  static const String prefsIsAdminLoggedIn = 'is_admin_logged_in';
  static const String prefsAdminId = 'cached_admin_id';
  static const String prefsAdminName = 'cached_admin_name';
  static const String prefsAdminEmail = 'cached_admin_email';
  static const String hiveCartBox = 'cart_box';
  static const String hiveCartKey = 'cart_items';

  // Business rules
  static const double freeDeliveryThreshold = 999;
  static const double deliveryFee = 40;
  static const double taxRatePercent = 5;

  // Simulated network
  static const Duration mockNetworkDelay = Duration(milliseconds: 700);
}
