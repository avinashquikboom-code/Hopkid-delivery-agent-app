class AppConstants {
  AppConstants._();

  static const String appName = 'Hopkid';
  static const String partnerTitle = 'Delivery Partner';
  static const String tagline = 'Pick • Deliver • Earn';
  static const String currencySymbol = '₹';

  // Production URL (commented out for local testing):
  // static const String apiBaseUrl = String.fromEnvironment(
  //   'API_BASE_URL',
  //   defaultValue: 'https://api.hopkid.hariharibol.com/api/v1',
  // );
  // Local backend URL on your Mac Wi-Fi IP (for physical Android/iPhone devices):
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.20.10.2:5005/api/v1',
  );

  static const Duration apiTimeout = Duration(seconds: 15);
  static const String tokenStorageKey = 'hopkid_partner_access_token';
  static const String refreshTokenKey = 'hopkid_partner_refresh_token';
}
