import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/foundation.dart';

import '../../app/router/app_router.dart';

class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _biometricsAvailable = false;

  Future<void> authenticate({bool allowDeviceCredential = false}) async {
    try {
      final result = await auth.authenticate(
        localizedReason: 'Unlock PennyWise',
        options: AuthenticationOptions(biometricOnly: !allowDeviceCredential),
      );

      bool isVerified = result;

      if (!mounted) return;

      if (isVerified) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      }
    } catch (e) {
      debugPrint("Biometric error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
    // Try authentication once automatically, but allow fallback later
    authenticate();
  }

  Future<void> _checkBiometrics() async {
    try {
      final available = await auth.getAvailableBiometrics();
      _biometricsAvailable = available.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking biometrics: $e');
      _biometricsAvailable = false;
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              onPressed: () => authenticate(),
              icon: const Icon(Icons.fingerprint, size: 35),
              label: const Text('Unlock with Biometrics'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => authenticate(allowDeviceCredential: true),
              icon: const Icon(Icons.lock_open, size: 26),
              label: const Text('Use device PIN / password'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            if (!_biometricsAvailable)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'No biometric sensor available or fingerprints not enrolled on this device.'
                  ' On an emulator use Extended Controls → Fingerprint (or run: adb -s <id> emu finger touch <id>)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            // Debug-only skip button so developers can open the app when
            // biometrics are unavailable or during testing on emulators.
            if (kDebugMode)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ElevatedButton.icon(
                  onPressed: () {
                    // This is intentionally debug-only. It allows quick access
                    // while developing/testing without changing app flows.
                    Navigator.pushReplacementNamed(context, AppRouter.home);
                  },
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Skip (dev only)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
