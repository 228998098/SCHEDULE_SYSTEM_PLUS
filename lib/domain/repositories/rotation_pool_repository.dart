import '../../domain/entities/rotation_pool.dart';

abstract class RotationPoolRepository {
  Future<List<RotationPool>> getAll();
  Future<RotationPool?> getById(int id);
  Future<List<RotationPool>> getEnabled();
  Future<RotationPool> create(RotationPool pool);
  Future<RotationPool> update(RotationPool pool);
  Future<void> delete(int id);
}
