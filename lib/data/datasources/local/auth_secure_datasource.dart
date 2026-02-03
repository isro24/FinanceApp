import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class AuthSecureDataSource {
  Future<void> savePin(String pin);
  Future<String?> getPin();
  Future<bool> hasPin();
  Future<void> setBiometricEnabled(bool enabled);
  Future<bool> isBiometricEnabled();
}

class AuthSecureDataSourceImpl implements AuthSecureDataSource {
  final FlutterSecureStorage _storage;
  static const String _keyPin = 'internal_pin';
  static const String _keyBiometricEnabled = 'biometric_enabled';

  AuthSecureDataSourceImpl(this._storage);

  @override
  Future<void> savePin(String pin) async {
    await _storage.write(key: _keyPin, value: pin);
  }

  @override
  Future<String?> getPin() async {
    return await _storage.read(key: _keyPin);
  }

  @override
  Future<bool> hasPin() async {
    final pin = await getPin();
    return pin != null && pin.isNotEmpty;
  }

  @override
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _keyBiometricEnabled, value: enabled.toString());
  }

  @override
  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _keyBiometricEnabled);
    return value == 'true';
  }
}
