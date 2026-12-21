class AppConstants {
  AppConstants._();

  static const String appName = 'Hopkid';
  static const String partnerTitle = 'Delivery Partner';
  static const String tagline = 'Pick • Deliver • Earn';
  static const String currencySymbol = '₹';

  // Configure via --dart-define=API_BASE_URL=https://api.hopkid.hariharibol.com/api/v1
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.hopkid.hariharibol.com/api/v1',
  );

  static const Duration apiTimeout = Duration(seconds: 15);
  static const String tokenStorageKey = 'hopkid_partner_access_token';
  static const String refreshTokenKey = 'hopkid_partner_refresh_token';
}
