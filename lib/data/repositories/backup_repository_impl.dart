import 'package:finance_app/data/datasources/local/backup_local_datasource.dart';
import 'package:finance_app/data/datasources/remote/backup_remote_datasource.dart';
import 'package:finance_app/domain/repositories/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  final BackupRemoteDataSource remoteDataSource;
  final BackupLocalDataSource localDataSource;

  BackupRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<(bool, String?)> uploadBackup() {
    return remoteDataSource.uploadBackup();
  }

  @override
  Future<(bool, String?)> signIn() {
    return remoteDataSource.signIn();
  }

  @override
  Future<(bool, String?)> restoreBackup() async {
    try {
      final tempFile = await localDataSource.getTempRestoreFile();

      final (success, msg) = await remoteDataSource.downloadBackupTo(tempFile);
      if (!success) return (false, msg);

      await localDataSource.replaceDbFile(tempFile);

      return (true, null);
    } catch (e) {
      return (false, 'Gagal memulihkan data: $e');
    }
  }

  @override
  Future<String?> getLastBackupDate() {
    return remoteDataSource.getLastBackupDate();
  }
}
