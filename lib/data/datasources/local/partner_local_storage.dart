import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/constants/app_constants.dart';

class PartnerLocalStorage {
  final FlutterSecureStorage _secureStorage;

  PartnerLocalStorage({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) =>
      _secureStorage.write(key: AppConstants.tokenStorageKey, value: token);

  Future<String?> getToken() =>
      _secureStorage.read(key: AppConstants.tokenStorageKey);

  Future<void> clearToken() =>
      _secureStorage.delete(key: AppConstants.tokenStorageKey);
}
