import 'package:finance_app/domain/repositories/backup_repository.dart';

class GetLastBackupDateUseCase {
  final BackupRepository _repository;

  GetLastBackupDateUseCase(this._repository);

  Future<String?> execute() {
    return _repository.getLastBackupDate();
  }
}
