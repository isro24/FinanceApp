import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

abstract class BackupRemoteDataSource {
  Future<(bool, String?)> uploadBackup();
  Future<(bool, String?)> restoreBackup();
  Future<(bool, String?)> downloadBackupTo(File destination);
  Future<String?> getLastBackupDate();
  Future<(bool, String?)> signIn();
}

class BackupRemoteDataSourceImpl implements BackupRemoteDataSource {
  static final BackupRemoteDataSourceImpl _instance =
      BackupRemoteDataSourceImpl._internal();
  factory BackupRemoteDataSourceImpl() => _instance;
  BackupRemoteDataSourceImpl._internal();

  // Constants
  static const String _dbFileName = 'finance.db';
  static const String _backupFileName = 'finance_backup.db';
  static const String _backupFolderName = 'Finance App Backup';
  static const String _appDataFolder = 'appDataFolder';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveAppdataScope, drive.DriveApi.driveFileScope],
  );

  GoogleSignInAccount? _account;

  void _log(String msg) => debugPrint('[BackupDataSource] $msg');

  // Mendapatkan Drive API
  Future<drive.DriveApi?> _getDriveApi({bool authenticate = true}) async {
    try {
      _account ??= await _googleSignIn.signInSilently();

      if (_account == null && authenticate) {
        _account = await _googleSignIn.signIn();
      }

      if (_account == null) return null;

      final headers = await _account!.authHeaders;
      final token = headers['Authorization']!.split(' ').last;

      final client = authenticatedClient(
        http.Client(),
        AccessCredentials(
          AccessToken(
            'Bearer',
            token,
            DateTime.now().toUtc().add(const Duration(hours: 1)),
          ),
          null,
          [drive.DriveApi.driveAppdataScope, drive.DriveApi.driveFileScope],
        ),
      );

      return drive.DriveApi(client);
    } catch (e) {
      _log('Auth error: $e');
      return null;
    }
  }

  // Mengunggah ke AppData (Tersembunyi)
  Future<void> _uploadToAppData(drive.DriveApi api, File file) async {
    final media = drive.Media(file.openRead(), await file.length());

    final list = await api.files.list(
      q: "name='$_backupFileName' and '$_appDataFolder' in parents",
      spaces: _appDataFolder,
    );

    if (list.files!.isNotEmpty) {
      await api.files.update(
        drive.File()..name = _backupFileName,
        list.files!.first.id!,
        uploadMedia: media,
      );
    } else {
      await api.files.create(
        drive.File()
          ..name = _backupFileName
          ..parents = [_appDataFolder],
        uploadMedia: media,
      );
    }
  }

  // Mengunggah ke Drive (Terlihat)
  Future<void> _uploadToDriveVisible(drive.DriveApi api, File file) async {
    final media = drive.Media(file.openRead(), await file.length());

    final folderQuery =
        "mimeType='application/vnd.google-apps.folder' "
        "and name='$_backupFolderName' "
        "and 'root' in parents";

    final folderList = await api.files.list(q: folderQuery);

    String folderId;
    if (folderList.files!.isNotEmpty) {
      folderId = folderList.files!.first.id!;
    } else {
      final folder = await api.files.create(
        drive.File()
          ..name = _backupFolderName
          ..mimeType = 'application/vnd.google-apps.folder'
          ..parents = ['root'],
      );
      folderId = folder.id!;
    }

    final filename = _backupFileName;

    final list = await api.files.list(
      q: "name='$filename' and '$folderId' in parents",
    );

    if (list.files!.isNotEmpty) {
      await api.files.update(
        drive.File()..name = filename,
        list.files!.first.id!,
        uploadMedia: media,
      );
    } else {
      await api.files.create(
        drive.File()
          ..name = filename
          ..parents = [folderId],
        uploadMedia: media,
      );
    }
  }

  // Implementasi Publik
  @override
  Future<(bool, String?)> signIn() async {
    try {
      // Selalu panggil signIn() untuk memicu picker akun
      _account = await _googleSignIn.signIn();
      if (_account == null) {
        return (false, 'Batal memilih akun');
      }
      return (true, null);
    } catch (e) {
      return (false, 'Gagal login: $e');
    }
  }

  @override
  Future<(bool, String?)> uploadBackup() async {
    try {
      final api = await _getDriveApi();
      if (api == null) {
        return (false, 'Gagal login ke Google');
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File(join(dir.path, _dbFileName));

      if (!await file.exists()) {
        return (false, 'Database tidak ditemukan');
      }

      await _uploadToAppData(api, file);
      await _uploadToDriveVisible(api, file);

      return (true, null);
    } catch (e) {
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> restoreBackup() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(join(dir.path, _dbFileName));
      return await downloadBackupTo(file);
    } catch (e) {
      return (false, e.toString());
    }
  }

  @override
  Future<(bool, String?)> downloadBackupTo(File destination) async {
    try {
      final api = await _getDriveApi();
      if (api == null) return (false, 'Login gagal');

      final list = await api.files.list(
        q: "name='$_backupFileName' and '$_appDataFolder' in parents",
        spaces: _appDataFolder,
      );

      if (list.files!.isEmpty) {
        return (false, 'Backup tidak ditemukan');
      }

      final media =
          await api.files.get(
                list.files!.first.id!,
                downloadOptions: drive.DownloadOptions.fullMedia,
              )
              as drive.Media;

      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }

      await destination.writeAsBytes(bytes);
      return (true, null);
    } catch (e) {
      return (false, e.toString());
    }
  }

  @override
  Future<String?> getLastBackupDate() async {
    try {
      final api = await _getDriveApi(authenticate: false);
      if (api == null) return null;

      final result = await api.files.list(
        q: "name='$_backupFileName' and '$_appDataFolder' in parents",
        spaces: _appDataFolder,
        $fields: 'files(modifiedTime)',
      );

      if (result.files == null || result.files!.isEmpty) return null;

      return result.files!.first.modifiedTime?.toLocal().toString();
    } catch (_) {
      return null;
    }
  }
}
