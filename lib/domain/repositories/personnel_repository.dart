import '../entities/personnel.dart';

abstract class PersonnelRepository {
  Future<List<Personnel>> getAll({String? squad, String? platoon, String? query});

  Future<Personnel?> getById(int id);

  Future<Personnel> create(Personnel personnel);

  Future<Personnel> update(Personnel personnel);

  Future<void> delete(int id);

  Future<List<Personnel>> getActive();

  Future<List<Personnel>> getAvailable({
    required DateTime date,
    required DateTime startTime,
    required DateTime endTime,
  });
}