abstract class BackupRepository {
  Future<(bool, String?)> uploadBackup();
  Future<(bool, String?)> restoreBackup();
  Future<String?> getLastBackupDate();
  Future<(bool, String?)> signIn();
}
