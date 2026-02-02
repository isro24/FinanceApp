import 'dart:io';
import 'package:finance_app/core/db/database_helper.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class BackupLocalDataSource {
  Future<File> getDbFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(join(dir.path, 'finance.db'));
  }

  Future<File> getTempRestoreFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(join(dir.path, 'temp_restore.db'));
  }

  Future<void> replaceDbFile(File tempFile) async {
    final dbFile = await getDbFile();

    await DatabaseHelper().closeDatabase();

    if (await tempFile.exists()) {
      await tempFile.copy(dbFile.path);
      await tempFile.delete();
    } else {
      throw Exception('Backup file not found during restore');
    }
  }
}
