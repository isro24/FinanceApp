import 'package:finance_app/domain/repositories/auth_repository.dart';

class SetAppLockStatusUseCase {
  final AuthRepository _repository;

  SetAppLockStatusUseCase(this._repository);

  Future<void> execute(bool isEnabled) {
    return _repository.setAppLockStatus(isEnabled);
  }
}
