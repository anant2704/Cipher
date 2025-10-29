import 'package:cipher/controllers/key_provider.dart';
import 'package:cipher/models/category.dart';
import 'package:cipher/models/entry.dart';
import 'package:cipher/services/crypto_service.dart';
import 'package:cipher/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:cipher/controllers/auth_controller.dart'; 

/// This controller handles all CRUD (Create, Read, Update, Delete)
/// operations for the vault data.
class VaultController {
  final Ref _ref;

  VaultController(this._ref);

  HiveService get _hive => _ref.read(hiveServiceProvider);
  CryptoService get _crypto => _ref.read(cryptoServiceProvider);

  /// Gets the Hive box for Entries.
  Box<Entry> getEntryBox() {
    final box = _hive.entryBox;
    if (box == null || !box.isOpen) throw Exception("Entry Box is not open.");
    return box;
  }
  
  /// Gets the Hive box for Categories.
  Box<Category> getCategoryBox() {
    final box = _hive.categoryBox;
    if (box == null || !box.isOpen) throw Exception("Category Box is not open.");
    return box;
  }

  // --- Entry Methods ---

  /// Adds a new entry to the vault.
  Future<void> addEntry({
    required String title,
    required String username,
    required String password,
    dynamic categoryKey, // Updated type
    String? url,
    String? notes,
  }) async {
    final masterKey = _ref.read(masterKeyProvider);
    if (masterKey == null) throw Exception("Vault is locked.");

    final encryptedPassword = await _crypto.encrypt(password, masterKey);

    final newEntry = Entry(
      title: title,
      username: username,
      encryptedPassword: encryptedPassword,
      createdAt: DateTime.now(),
      categoryKey: categoryKey, // Updated field
      url: url,
      notes: notes,
    );

    await getEntryBox().add(newEntry);
  }

  /// Updates an existing entry.
  Future<void> updateEntry({
    required Entry existingEntry, 
    required String title,
    required String username,
    required String password, 
    dynamic categoryKey, // Updated type
    String? url,
    String? notes,
  }) async {
    final masterKey = _ref.read(masterKeyProvider);
    if (masterKey == null) throw Exception("Vault is locked.");

    final encryptedPassword = await _crypto.encrypt(password, masterKey);

    existingEntry.title = title;
    existingEntry.username = username;
    existingEntry.encryptedPassword = encryptedPassword; 
    existingEntry.categoryKey = categoryKey; // Updated field
    existingEntry.url = url;
    existingEntry.notes = notes;

    await existingEntry.save();
  }

  /// Deletes an entry from the vault.
  Future<void> deleteEntry(Entry entry) async {
    await entry.delete();
  }

  /// Decrypts the password for a given entry.
  Future<String> decryptPassword(Entry entry) async {
    final masterKey = _ref.read(masterKeyProvider);
    if (masterKey == null) throw Exception("Vault is locked.");

    final decrypted = await _crypto.decrypt(entry.encryptedPassword, masterKey);
    return decrypted ?? "!!DECRYPTION FAILED!!";
  }

  // --- Category Methods (NEW) ---

  /// Adds a new category.
  Future<void> addCategory({required String name, String? iconName}) async {
    final newCategory = Category(name: name, iconName: iconName);
    // Use name as the key for simplicity and uniqueness? Or let Hive generate?
    // Let Hive generate for now. Can enforce uniqueness later if needed.
    await getCategoryBox().add(newCategory);
  }

  /// Updates an existing category.
  Future<void> updateCategory(Category category, {required String name, String? iconName}) async {
    category.name = name;
    category.iconName = iconName;
    await category.save();
  }

  /// Deletes a category.
  Future<void> deleteCategory(Category category) async {
    // Optional: Find all entries using this category and set their categoryKey to null
    final entries = getEntryBox().values.where((e) => e.categoryKey == category.key).toList();
    for (var entry in entries) {
      entry.categoryKey = null;
      await entry.save();
    }
    // Delete the category itself
    await category.delete();
  }

  /// Gets a category by its key.
  Category? getCategoryByKey(dynamic key) {
     if (key == null) return null;
     try {
       return getCategoryBox().get(key);
     } catch (_) {
       return null; // Handle cases where key might be invalid after deletion etc.
     }
  }

}

// --- Riverpod Providers ---

final vaultControllerProvider = Provider((ref) {
  return VaultController(ref);
});

/// Stream provider for all entries (unchanged, but now includes categoryKey)
final allEntriesProvider = StreamProvider<List<Entry>>((ref) {
  // ... (rest of the provider code is unchanged) ...
  final isAuthenticated = ref.watch(authStateProvider);
  if (!isAuthenticated) return Stream.value([]);
  final hiveService = ref.read(hiveServiceProvider);
  final entryBox = hiveService.entryBox;
  if (entryBox == null || !entryBox.isOpen) {
     print("Error: allEntriesProvider accessed but entryBox is not open!");
     return Stream.value([]);
  }
  return entryBox.watch().map((_) => entryBox.values.toList()).newStreamWithInitialValue(entryBox.values.toList());
});


// --- NEW Category Provider ---
/// Stream provider for all categories.
final allCategoriesProvider = StreamProvider<List<Category>>((ref) {
  // Depends on auth state like the entries provider
  final isAuthenticated = ref.watch(authStateProvider);
  if (!isAuthenticated) return Stream.value([]); 
  
  final hiveService = ref.read(hiveServiceProvider);
  final categoryBox = hiveService.categoryBox;

  if (categoryBox == null || !categoryBox.isOpen) {
     print("Error: allCategoriesProvider accessed but categoryBox is not open!");
     return Stream.value([]);
  }

  // Watch the box and return the list, providing the initial value
  return categoryBox.watch().map((_) => categoryBox.values.toList()).newStreamWithInitialValue(categoryBox.values.toList());
});
// --- END NEW Category Provider ---


final decryptedPasswordProvider = FutureProvider.family<String, Entry>((ref, entry) {
  // ... (rest of the provider code is unchanged) ...
   final isAuthenticated = ref.watch(authStateProvider);
  if (!isAuthenticated) {
    throw Exception("Cannot decrypt password while vault is locked.");
  }
  final vaultController = ref.watch(vaultControllerProvider);
  return vaultController.decryptPassword(entry);
});


// --- Helper Extension ---
/// Adds a method to Stream to yield an initial value immediately.
extension StreamInitialValue<T> on Stream<T> {
  Stream<T> newStreamWithInitialValue(T initialValue) async* {
    yield initialValue;
    await for (final value in this) {
      yield value;
    }
  }
}