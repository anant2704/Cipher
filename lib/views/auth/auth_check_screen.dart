import 'package:cipher/controllers/auth_controller.dart';
import 'package:cipher/views/auth/setup_vault_screen.dart';
import 'package:cipher/views/auth/unlock_screen.dart';
import 'package:cipher/views/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This is the "gatekeeper" widget.
/// It checks the auth state and shows the correct screen.
class AuthCheckScreen extends ConsumerWidget {
  const AuthCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the simple auth state (are we unlocked?)
    final isUnlocked = ref.watch(authStateProvider);

    if (isUnlocked) {
      // If unlocked, show the main app
      return const HomeScreen();
    }

    // If locked, check if a vault exists
    final vaultSetup = ref.watch(isVaultSetupProvider);

    return vaultSetup.when(
      data: (isSetup) {
        // Data is loaded
        if (isSetup) {
          // Vault exists, show the Unlock screen
          return const UnlockScreen();
        } else {
          // No vault, show the Setup screen
          return const SetupVaultScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text('Error: $err'),
        ),
      ),
    );
  }
}