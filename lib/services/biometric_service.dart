import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// True when the device can authenticate the owner at all.
  Future<bool> get canAuthenticate async {
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Shows the system biometric / device-credential prompt. Returns true
  /// only when the owner authenticated successfully.
  Future<bool> authenticate() async {
    try {
      final data = await _auth.authenticate(
        localizedReason: 'Authenticate to export the collected feedback',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      return data;
    } catch (_) {
      return false;
    }
  }
}
