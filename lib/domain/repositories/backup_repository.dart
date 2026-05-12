abstract class BackupRepository {
  Future<String> createBackup();

  Future<bool> restoreFromBackup(String filePath);

  Future<List<String>> listBackups();

  Future<bool> deleteBackup(String filePath);
}