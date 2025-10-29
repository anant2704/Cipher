import 'dart:convert';
import 'package:cryptography/cryptography.dart'; // <-- Need this import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cipher/models/category.dart';
import 'package:cipher/models/entry.dart';
import 'package:cipher/services/crypto_service.dart'; // <-- Need this import

/// This service manages opening and closing encrypted Hive boxes.
class HiveService {
  final Ref _ref; // <-- Add Ref
  HiveService(this._ref); // <-- Add constructor

  // These are the database "boxes"
  Box<Category>? categoryBox;
  Box<Entry>? entryBox;

  static const String categoryBoxName = 'categories';
  static const String entryBoxName = 'entries';

  /// We must register our models with Hive *before* the app runs
  static void registerAdapters() {
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(EntryAdapter());
  }

  /// Generates encryption keys from the single master key
  /// and opens the encrypted databases.
  // FIX: Pass the SecretKey object, not the string
  Future<void> openBoxes(SecretKey masterKey) async {
    final crypto = _ref.read(cryptoServiceProvider);

    // 1. Define unique "info" strings (salts) for each box
    final categoryInfo = utf8.encode('categories');
    final entryInfo = utf8.encode('entries');

    // 2. Derive two *new*, full-strength 32-byte keys
    final categorySecretKey = await crypto.deriveKey(masterKey, categoryInfo);
    final entrySecretKey = await crypto.deriveKey(masterKey, entryInfo);

    // 3. Extract the raw bytes (this is what Hive needs)
    final categoryKeyBytes = await categorySecretKey.extractBytes();
    final entryKeyBytes = await entrySecretKey.extractBytes();
    
    // 4. Open the encrypted boxes
    // HiveAesCipher REQUIRES a 32-byte key, which we now have.
    categoryBox = await Hive.openBox<Category>(
      categoryBoxName,
      encryptionCipher: HiveAesCipher(categoryKeyBytes),
    );
    
    entryBox = await Hive.openBox<Entry>(
      entryBoxName,
      encryptionCipher: HiveAesCipher(entryKeyBytes),
    );
  }

  /// Closes all open boxes
  Future<void> closeBoxes() async {
    await categoryBox?.close();
    await entryBox?.close();
  }

  bool areBoxesOpen() {
    return categoryBox?.isOpen ?? false;
  }
}

// Riverpod provider
final hiveServiceProvider = Provider((ref) {
  // Pass the ref to the service
  return HiveService(ref);
});