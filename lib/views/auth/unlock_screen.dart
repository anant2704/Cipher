import 'package:cipher/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart'; // We need this import

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  bool _isLoading = true;
  String _errorMessage = '';
  final LocalAuthentication _localAuth = LocalAuthentication(); // Add this

  @override
  void initState() {
    super.initState();
    // Try to unlock as soon as the screen loads
    _tryUnlock();
  }

  Future<void> _tryUnlock() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // --- THIS IS THE NEW, CORRECT LOGIC ---

      // 1. Check if we *can* use biometrics
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Biometrics not available. Please enable a screen lock.';
        });
        return;
      }

      // 2. Show the biometric prompt
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to unlock your Cipher vault',
        options: const AuthenticationOptions(
          biometricOnly: true,
        ),
      );

      // 3. If successful, THEN unlock the vault
      if (didAuthenticate && mounted) {
        final authController = ref.read(authControllerProvider);
        final success = await authController.unlockVault();

        if (success) {
          ref.read(authStateProvider.notifier).state = true;
        } else {
          // This should not happen if auth succeeded, but just in case
          setState(() {
            _isLoading = false;
            _errorMessage = 'Vault key not found. Please try re-creating the vault.';
          });
        }
      } else if (mounted) {
        // User canceled the prompt
        setState(() {
          _isLoading = false;
          _errorMessage = 'Unlock canceled. Please try again.';
        });
      }
      // --- END OF NEW LOGIC ---

    } on PlatformException catch (e) {
      // This happens if biometrics fail (e.g., too many attempts)
      setState(() {
        _isLoading = false;
        _errorMessage = 'Authentication failed. Please lock and unlock your device and try again. Error: ${e.message}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unknown error occurred: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              'Vault is Locked',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _tryUnlock,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Unlock Vault'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}