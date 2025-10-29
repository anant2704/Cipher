import 'package:cipher/controllers/key_provider.dart'; // <-- Add Import
import 'package:cipher/services/crypto_service.dart';
import 'package:cipher/services/hive_service.dart';
import 'package:cipher/services/secure_storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

class AuthController {
  final Ref _ref;

  // Get services
  CryptoService get _crypto => _ref.read(cryptoServiceProvider);
  SecureStorageService get _secureStorage => _ref.read(secureStorageServiceProvider);
  HiveService get _hive => _ref.read(hiveServiceProvider);
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthController(this._ref);

  Future<bool> isVaultSetup() {
    return _secureStorage.isVaultSetup();
  }

  Future<bool> hasDeviceLock() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final isSupported = await _localAuth.isDeviceSupported();
    return canCheck && isSupported;
  }

  Future<bool> createVault() async {
    try {
      final key = await _crypto.generateDatabaseKey();
      final keyString = await _crypto.exportKey(key);

      await _secureStorage.saveVaultKey(keyString);
      await _hive.openBoxes(key); 
      await _secureStorage.saveVaultSetupFlag();
      
      // FIX: Save the key to our in-memory provider
      _ref.read(masterKeyProvider.notifier).state = key;
      
      return true;
    } catch (e, stackTrace) { 
      print("!!! FAILED TO CREATE VAULT: $e");
      print("!!! STACK TRACE: $stackTrace");
      return false;
    }
  }

  Future<bool> unlockVault() async {
    try {
      if (_hive.areBoxesOpen()) return true;

      final keyString = await _secureStorage.getVaultKey();
      if (keyString == null) {
        return false;
      }
      
      final key = _crypto.importKey(keyString);
      await _hive.openBoxes(key); 
      
      // FIX: Save the key to our in-memory provider
      _ref.read(masterKeyProvider.notifier).state = key;
      
      return _hive.areBoxesOpen();
      
    } catch (e, stackTrace) { 
      print("!!! FAILED TO UNLOCK VAULT: $e");
      print("!!! STACK TRACE: $stackTrace");
      return false;
    }
  }

  // --- NEW METHOD ---
  /// Locks the vault, clears keys, and closes the database
  Future<void> lockVault() async {
    await _hive.closeBoxes();
    _ref.read(masterKeyProvider.notifier).state = null;
    _ref.read(authStateProvider.notifier).state = false;
  }
}

// --- Riverpod Providers ---

final authControllerProvider = Provider((ref) {
  return AuthController(ref);
});

final isVaultSetupProvider = FutureProvider<bool>((ref) async {
  final authController = ref.watch(authControllerProvider);
  return authController.isVaultSetup();
});

final authStateProvider = StateProvider<bool>((ref) => false);