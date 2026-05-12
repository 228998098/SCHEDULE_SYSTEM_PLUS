import '../../core/utils/date_utils.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/repositories/personnel_repository.dart';
import '../datasources/database_helper.dart';
import '../models/personnel_model.dart';

class PersonnelRepositoryImpl implements PersonnelRepository {
  final DatabaseHelper _db;

  PersonnelRepositoryImpl(this._db);

  @override
  Future<List<Personnel>> getAll({String? squad, String? platoon, String? query}) async {
    final conditions = <String>[];
    final args = <dynamic>[];

    if (squad != null && squad.isNotEmpty) {
      conditions.add('squad = ?');
      args.add(squad);
    }
    if (platoon != null && platoon.isNotEmpty) {
      conditions.add('platoon = ?');
      args.add(platoon);
    }
    if (query != null && query.isNotEmpty) {
      conditions.add('(name LIKE ? OR rank LIKE ?)');
      args.addAll(['%$query%', '%$query%']);
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final rows = await _db.query(
      'personnel',
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'squad, platoon, name',
    );

    return rows.map((row) => PersonnelModel.fromMap(row)).toList();
  }

  @override
  Future<Personnel?> getById(int id) async {
    final row = await _db.querySingle('personnel', where: 'id = ?', whereArgs: [id]);
    if (row == null) return null;

    final unavailableRows = await _db.query(
      'unavailable_times',
      where: 'personnel_id = ?',
      whereArgs: [id],
    );

    return PersonnelModel.fromDatabase(row, unavailableTimeRows: unavailableRows);
  }

  @override
  Future<Personnel> create(Personnel personnel) async {
    final map = PersonnelModel.toMap(personnel);
    map.remove('id');
    final id = await _db.insert('personnel', map);
    return personnel.copyWith(id: id);
  }

  @override
  Future<Personnel> update(Personnel personnel) async {
    final map = PersonnelModel.toMap(personnel);
    map['updated_at'] = AppDateUtils.toIsoDateTime(DateTime.now());
    await _db.update('personnel', map, 'id = ?', [personnel.id]);
    return personnel;
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete('unavailable_times', 'personnel_id = ?', [id]);
    await _db.delete('personnel', 'id = ?', [id]);
  }

  @override
  Future<List<Personnel>> getActive() async {
    final rows = await _db.query(
      'personnel',
      where: 'status = ?',
      whereArgs: [PersonnelStatus.active.name],
      orderBy: 'squad, platoon, name',
    );
    return rows.map((row) => PersonnelModel.fromMap(row)).toList();
  }

  @override
  Future<List<Personnel>> getAvailable({
    required DateTime date,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final dateStr = AppDateUtils.toIsoDate(date);
    final startStr = startTime.toIso8601String();
    final endStr = endTime.toIso8601String();

    final rows = await _db.rawQuery('''
      SELECT p.* FROM personnel p
      WHERE p.status = 'active'
        AND (p.is_new_recruit = 0 OR p.recruit_grace_days IS NULL
          OR julianday(?) > julianday(p.recruit_join_date, '+' || p.recruit_grace_days || ' days'))
        AND p.id NOT IN (
          SELECT ut.personnel_id FROM unavailable_times ut
          WHERE ut.mode = 'unavailable'
            AND ut.start_datetime < ?
            AND ut.end_datetime > ?
        )
      ORDER BY p.fairness_score_day + p.fairness_score_night ASC
    ''', [dateStr, endStr, startStr]);

    return rows.map((row) => PersonnelModel.fromMap(row)).toList();
  }
}