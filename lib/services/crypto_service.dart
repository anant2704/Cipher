import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Handles all cryptographic operations.
class CryptoService {
  // --- Asymmetric Encryption (PBKDF2) for Master Password ---

  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 300000, // High number of iterations
    bits: 256, // 256-bit key
  );

  /// Stretches a user's password into a 256-bit key.
  Future<SecretKey> stretchPassword(String password, List<int> salt) async {
    return _pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
  }

  // --- Symmetric Encryption (AES) for DatabaseKey & Passwords ---

  final _aes = AesGcm.with256bits();

  /// Generates a new, random 12-byte (96-bit) salt.
  List<int> generateSalt() {
    return _aes.newNonce();
  }

  /// Encrypts a piece of data.
  Future<String> encrypt(String data, SecretKey key) async {
    final nonce = _aes.newNonce(); // 12-byte nonce
    final dataBytes = utf8.encode(data);

    final secretBox = await _aes.encrypt(
      dataBytes,
      secretKey: key,
      nonce: nonce,
    );

    // Combine nonce + ciphertext
    final combined = nonce + secretBox.cipherText;
    return base64Encode(combined); // Return as Base64 string
  }

  /// Decrypts a Base64-encoded string.
  Future<String?> decrypt(String base64Data, SecretKey key) async {
    try {
      final combined = base64Decode(base64Data);
      final nonce = combined.sublist(0, 12);
      final cipherText = combined.sublist(12);

      final secretBox = SecretBox(
        cipherText,
        nonce: nonce,
        mac: Mac.empty,
      );

      final decryptedBytes = await _aes.decrypt(
        secretBox,
        secretKey: key,
      );

      return utf8.decode(decryptedBytes);
    } catch (e) {
      return null;
    }
  }

  /// Generates a new, random 256-bit (32-byte) key.
  Future<SecretKey> generateDatabaseKey() async {
    return _aes.newSecretKey();
  }

  /// Exports a SecretKey to a Base64 string for storage.
  Future<String> exportKey(SecretKey key) async {
    final bytes = await key.extractBytes();
    return base64Encode(bytes);
  }

  /// Imports a Base64 string back into a SecretKey.
  SecretKey importKey(String base64Key) {
    return SecretKey(base64Decode(base64Key));
  }
  
  // --- NEW METHOD ---
  /// Uses HKDF to derive a new 32-byte (256-bit) key from a master key.
  Future<SecretKey> deriveKey(SecretKey masterKey, List<int> info) async {
    final hkdf = Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 32, // We want a 32-byte key
    );
    
    return hkdf.deriveKey(
      secretKey: masterKey,
      nonce: info, // "info" is like a salt for HKDF
    );
  }
}

// Riverpod provider
final cryptoServiceProvider = Provider((ref) {
  return CryptoService();
});