import 'package:finance_app/domain/repositories/backup_repository.dart';

class RestoreBackupUseCase {
  final BackupRepository _repository;

  RestoreBackupUseCase(this._repository);

  Future<(bool, String?)> execute() {
    return _repository.restoreBackup();
  }
}
