import 'package:finance_app/data/datasources/local/auth_local_datasource.dart';
import 'package:finance_app/data/datasources/local/auth_secure_datasource.dart';
import 'package:finance_app/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;
  final AuthSecureDataSource _secureDataSource;
  final SharedPreferences _prefs;
  static const String _keyAppLock = 'app_lock_enabled';

  AuthRepositoryImpl(
    this._localDataSource,
    this._secureDataSource,
    this._prefs,
  );

  @override
  Future<bool> authenticateBiometric() async {
    return await _localDataSource.authenticateBiometric();
  }

  @override
  Future<bool> isBiometricAvailable() async {
    return await _localDataSource.isBiometricAvailable();
  }

  @override
  Future<bool> getAppLockStatus() async {
    return _prefs.getBool(_keyAppLock) ?? false;
  }

  @override
  Future<void> setAppLockStatus(bool isEnabled) async {
    await _prefs.setBool(_keyAppLock, isEnabled);
  }

  @override
  Future<void> savePin(String pin) async {
    await _secureDataSource.savePin(pin);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final savedPin = await _secureDataSource.getPin();
    return savedPin == pin;
  }

  @override
  Future<bool> hasPin() async {
    return await _secureDataSource.hasPin();
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return await _secureDataSource.isBiometricEnabled();
  }

  @override
  Future<void> setBiometricEnabled(bool isEnabled) async {
    await _secureDataSource.setBiometricEnabled(isEnabled);
  }

  @override
  Future<String> getLockMethod() async {
    return _prefs.getString('lock_method') ?? 'app_pin';
  }

  @override
  Future<void> setLockMethod(String method) async {
    await _prefs.setString('lock_method', method);
  }
}
