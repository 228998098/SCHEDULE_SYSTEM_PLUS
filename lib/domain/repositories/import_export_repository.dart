import '../entities/personnel.dart';

abstract class ImportExportRepository {
  Future<List<Personnel>> importPersonnel(String filePath);

  Future<void> exportPersonnel(List<Personnel> personnel, String filePath);

  Future<void> exportStatistics(Map<String, dynamic> data, String filePath);
}