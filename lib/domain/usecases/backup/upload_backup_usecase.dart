import 'package:finance_app/domain/repositories/backup_repository.dart';

class UploadBackupUseCase {
  final BackupRepository _repository;

  UploadBackupUseCase(this._repository);

  Future<(bool, String?)> execute() {
    return _repository.uploadBackup();
  }
}
