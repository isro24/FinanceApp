import 'package:finance_app/domain/repositories/auth_repository.dart';

class SavePinUseCase {
  final AuthRepository _repository;
  SavePinUseCase(this._repository);
  Future<void> execute(String pin) => _repository.savePin(pin);
}

class VerifyPinUseCase {
  final AuthRepository _repository;
  VerifyPinUseCase(this._repository);
  Future<bool> execute(String pin) => _repository.verifyPin(pin);
}

class HasPinUseCase {
  final AuthRepository _repository;
  HasPinUseCase(this._repository);
  Future<bool> execute() => _repository.hasPin();
}

class AuthenticateBiometricUseCase {
  final AuthRepository _repository;
  AuthenticateBiometricUseCase(this._repository);
  Future<bool> execute() => _repository.authenticateBiometric();
}

class IsBiometricAvailableUseCase {
  final AuthRepository _repository;
  IsBiometricAvailableUseCase(this._repository);
  Future<bool> execute() => _repository.isBiometricAvailable();
}

class IsBiometricEnabledUseCase {
  final AuthRepository _repository;
  IsBiometricEnabledUseCase(this._repository);
  Future<bool> execute() => _repository.isBiometricEnabled();
}

class SetBiometricEnabledUseCase {
  final AuthRepository _repository;
  SetBiometricEnabledUseCase(this._repository);
  Future<void> execute(bool enabled) =>
      _repository.setBiometricEnabled(enabled);
}

class GetLockMethodUseCase {
  final AuthRepository _repository;
  GetLockMethodUseCase(this._repository);
  Future<String> execute() => _repository.getLockMethod();
}

class SetLockMethodUseCase {
  final AuthRepository _repository;
  SetLockMethodUseCase(this._repository);
  Future<void> execute(String method) => _repository.setLockMethod(method);
}
