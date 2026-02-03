import 'package:finance_app/domain/repositories/auth_repository.dart';

class GetAppLockStatusUseCase {
  final AuthRepository _repository;

  GetAppLockStatusUseCase(this._repository);

  Future<bool> execute() {
    return _repository.getAppLockStatus();
  }
}
