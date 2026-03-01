// lib/services/auth_storage.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthStorage {
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'bash_auth_token';
  static const String _pinKey = 'bash_user_pin';
  static const String _bioKey = 'bash_bio_enabled';

  // initialize if needed
  static Future<void> init() async {
    // currently nothing to init, but kept for parity
    return;
  }

  // Token
  static Future<void> saveToken(String token) async =>
      _storage.write(key: _tokenKey, value: token);
  static Future<String?> readToken() async => _storage.read(key: _tokenKey);
  static Future<void> clearToken() async => _storage.delete(key: _tokenKey);

  // PIN
  static Future<void> savePin(String pin) async =>
      _storage.write(key: _pinKey, value: pin);
  static Future<String?> readPin() async => _storage.read(key: _pinKey);
  static Future<void> clearPin() async => _storage.delete(key: _pinKey);

  // Biometrics flag
  static Future<void> setBiometricEnabled(bool v) async =>
      _storage.write(key: _bioKey, value: v ? '1' : '0');
  static Future<bool> isBiometricEnabled() async {
    final v = await _storage.read(key: _bioKey);
    return v == '1';
  }

  // Biometric auth (fingerprint / face)
  static Future<bool> authenticateBiometric(
      {String reason = 'Authenticate to continue'}) async {
    final auth = LocalAuthentication();
    final can = await auth.canCheckBiometrics;
    if (!can) return false;
    try {
      final didAuthenticate = await auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true),
      );
      return didAuthenticate;
    } catch (e) {
      return false;
    }
  }
}
