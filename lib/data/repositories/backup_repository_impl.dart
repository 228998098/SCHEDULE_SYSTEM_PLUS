import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;
import '../../core/constants/app_constants.dart';
import '../../domain/repositories/backup_repository.dart';
import '../datasources/database_helper.dart';

class BackupRepositoryImpl implements BackupRepository {
  final DatabaseHelper _db;

  BackupRepositoryImpl(this._db);

  @override
  Future<String> createBackup() async {
    final dbPath = await _db.getDatabasePath();
    final backupDir = p.dirname(dbPath);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupPath = p.join(
      backupDir,
      'backup_${AppConstants.dbFileName.replaceAll('.db', '_$timestamp.db')}',
    );

    await _db.rawQuery("VACUUM INTO '$backupPath'");
    return backupPath;
  }

  @override
  Future<bool> restoreFromBackup(String filePath) async {
    try {
      await _db.close();
      final dbPath = await _db.getDatabasePath();
      await _db.rawQuery("ATTACH DATABASE '$filePath' AS backup");
      await _db.rawQuery("VACUUM INTO '$dbPath'");
      await _db.rawQuery('DETACH DATABASE backup');
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<String>> listBackups() async {
    final dbPath = await _db.getDatabasePath();
    final backupDir = p.dirname(dbPath);
    final pattern = 'backup_${AppConstants.dbFileName.replaceAll('.db', '_')}';

    try {
      final dir = Directory(backupDir);
      if (!await dir.exists()) return [];

      return dir
          .listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith(pattern))
          .map((f) => f.path)
          .sorted((a, b) => b.compareTo(a))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> deleteBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}