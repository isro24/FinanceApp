import 'package:finance_app/domain/repositories/backup_repository.dart';

class SignInUseCase {
  final BackupRepository _repository;

  SignInUseCase(this._repository);

  Future<(bool, String?)> execute() {
    return _repository.signIn();
  }
}
