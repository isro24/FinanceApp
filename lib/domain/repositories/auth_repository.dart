abstract class AuthRepository {
  Future<bool> authenticateBiometric();
  Future<bool> isBiometricAvailable();
  Future<bool> getAppLockStatus();
  Future<void> setAppLockStatus(bool isEnabled);
  Future<void> savePin(String pin);
  Future<bool> verifyPin(String pin);
  Future<bool> hasPin();
  Future<bool> isBiometricEnabled();
  Future<void> setBiometricEnabled(bool isEnabled);
  Future<String> getLockMethod();
  Future<void> setLockMethod(String method);
}
