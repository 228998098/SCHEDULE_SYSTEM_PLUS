import '../../domain/entities/rotation_pool.dart';
import '../../domain/repositories/rotation_pool_repository.dart';
import '../datasources/database_helper.dart';
import '../models/rotation_pool_model.dart';

class RotationPoolRepositoryImpl implements RotationPoolRepository {
  final DatabaseHelper _db;

  RotationPoolRepositoryImpl(this._db);

  @override
  Future<List<RotationPool>> getAll() async {
    final rows = await _db.query('rotation_pools', orderBy: 'created_at DESC');
    return rows.map(RotationPoolModel.fromMap).toList();
  }

  @override
  Future<RotationPool?> getById(int id) async {
    final row = await _db.querySingle('rotation_pools', where: 'id = ?', whereArgs: [id]);
    if (row == null) return null;
    return RotationPoolModel.fromMap(row);
  }

  @override
  Future<List<RotationPool>> getEnabled() async {
    final rows = await _db.query('rotation_pools',
        where: 'enabled = ?', whereArgs: [1], orderBy: 'created_at DESC');
    return rows.map(RotationPoolModel.fromMap).toList();
  }

  @override
  Future<RotationPool> create(RotationPool pool) async {
    final map = RotationPoolModel.toMap(pool);
    map['created_at'] = DateTime.now().toIso8601String();
    final id = await _db.insert('rotation_pools', map);
    return pool.copyWith(id: id);
  }

  @override
  Future<RotationPool> update(RotationPool pool) async {
    final map = RotationPoolModel.toMap(pool);
    map['updated_at'] = DateTime.now().toIso8601String();
    map.remove('created_at');
    await _db.update('rotation_pools', map, 'id = ?', [pool.id]);
    return pool;
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete('rotation_pools', 'id = ?', [id]);
  }
}
