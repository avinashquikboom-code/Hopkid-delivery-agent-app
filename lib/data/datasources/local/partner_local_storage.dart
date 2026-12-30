import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';

class PartnerLocalStorage {
  final FlutterSecureStorage _secureStorage;

  PartnerLocalStorage({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) =>
      _secureStorage.write(key: AppConstants.tokenStorageKey, value: token);

  Future<void> saveRefreshToken(String refreshToken) => _secureStorage.write(
    key: AppConstants.refreshTokenKey,
    value: refreshToken,
  );

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await saveToken(accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await saveRefreshToken(refreshToken);
    }
  }

  Future<String?> getToken() =>
      _secureStorage.read(key: AppConstants.tokenStorageKey);

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: AppConstants.refreshTokenKey);

  Future<void> clearToken() =>
      _secureStorage.delete(key: AppConstants.tokenStorageKey);

  Future<void> clearSession() async {
    await _secureStorage.delete(key: AppConstants.tokenStorageKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
  }
}
