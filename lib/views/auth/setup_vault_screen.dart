import 'package:cipher/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SetupVaultScreen extends ConsumerStatefulWidget {
  const SetupVaultScreen({super.key});

  @override
  ConsumerState<SetupVaultScreen> createState() => _SetupVaultScreenState();
}

class _SetupVaultScreenState extends ConsumerState<SetupVaultScreen> {
  bool _isLoading = false;
  String _errorMessage = '';

  void _createVault() async {
    setState(() {
      _isLoading = true; 
      _errorMessage = '';
    });

    final authController = ref.read(authControllerProvider);
    
    // First, check if device lock is enabled
    final hasLock = await authController.hasDeviceLock();
    
    if (!hasLock && mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Please set up a screen lock (PIN, Pattern, or Biometrics) on your device to continue.';
      });
      return;
    }

    // Try to create the vault
    final success = await authController.createVault();

    if (mounted) { 
      setState(() {
        _isLoading = false;
      });

      if (success) {
        ref.read(authStateProvider.notifier).state = true;
      } else {
        setState(() {
          _errorMessage = 'Failed to create vault. You may have canceled the biometric prompt.';
        });
      }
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
            const Icon(Icons.security, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              'Welcome to Cipher',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'This app uses your device\'s screen lock (PIN, Pattern, or Biometrics) to secure your vault. No master password needed.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              ),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _createVault,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: const Text(
                      'Create & Secure Vault',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}