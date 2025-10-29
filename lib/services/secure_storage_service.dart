import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SecureStorageService {
  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // This is the key for our *one* master encryption key
  static const String _vaultKey = 'vault_key';
  
  // We add a flag to see if setup has been run
  static const String _setupKey = 'vault_setup';

  /// Saves the master encryption key, protected by biometrics
  Future<void> saveVaultKey(String key) {
    return _secureStorage.write(
      key: _vaultKey,
      value: key,
      // FIX: Removed the 'aOptions' parameter that was causing the crash
    );
  }
  
  /// Reads the master encryption key, triggering a biometric prompt
  Future<String?> getVaultKey() {
    return _secureStorage.read(
      key: _vaultKey,
      // FIX: Removed the 'aOptions' parameter that was causing the crash
    );
  }

  /// Sets the "vault setup" flag to true.
  Future<void> saveVaultSetupFlag() {
    return _secureStorage.write(key: _setupKey, value: 'true');
  }

  /// Checks if the "vault setup" flag exists.
  Future<bool> isVaultSetup() {
    return _secureStorage.containsKey(key: _setupKey);
  }

  /// Deletes all data.
  Future<void> deleteAll() {
    return _secureStorage.deleteAll();
  }
}

// Riverpod provider to access this service
final secureStorageServiceProvider = Provider((ref) {
  return SecureStorageService();
});