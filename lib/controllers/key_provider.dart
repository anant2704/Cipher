import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This provider holds the master encryption key *in memory*
/// only while the app is unlocked.
/// It is null when the app is locked.
final masterKeyProvider = StateProvider<SecretKey?>((ref) => null);