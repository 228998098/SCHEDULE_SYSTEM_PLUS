import '../../core/utils/date_utils.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/database_helper.dart';
import '../models/schedule_model.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  final DatabaseHelper _db;

  ScheduleRepositoryImpl(this._db);

  @override
  Future<List<Schedule>> getByDate(DateTime date) async {
    final dateStr = AppDateUtils.toIsoDate(date);
    final rows = await _db.query(
      'schedules',
      where: 'date = ?',
      whereArgs: [dateStr],
      orderBy: 'start_time',
    );
    return rows.map((row) => ScheduleModel.fromMap(row)).toList();
  }

  @override
  Future<List<Schedule>> getByDateRange(DateTime start, DateTime end) async {
    final startStr = AppDateUtils.toIsoDate(start);
    final endStr = AppDateUtils.toIsoDate(end);
    final rows = await _db.query(
      'schedules',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'date, start_time',
    );
    return rows.map((row) => ScheduleModel.fromMap(row)).toList();
  }

  @override
  Future<List<Schedule>> getByPostId(int postId, DateTime date) async {
    final dateStr = AppDateUtils.toIsoDate(date);
    final rows = await _db.query(
      'schedules',
      where: 'post_id = ? AND date = ?',
      whereArgs: [postId, dateStr],
      orderBy: 'start_time',
    );
    return rows.map((row) => ScheduleModel.fromMap(row)).toList();
  }

  @override
  Future<Schedule?> getById(int id) async {
    final row = await _db.querySingle('schedules', where: 'id = ?', whereArgs: [id]);
    if (row == null) return null;
    return ScheduleModel.fromMap(row);
  }

  @override
  Future<Schedule> create(Schedule schedule) async {
    final map = ScheduleModel.toMap(schedule);
    map.remove('id');
    final id = await _db.insert('schedules', map);
    await _insertSchedulePersonnel(id, schedule.personnelIds);
    return schedule.copyWith(id: id);
  }

  @override
  Future<List<Schedule>> createBatch(List<Schedule> schedules) async {
    final results = <Schedule>[];

    for (final schedule in schedules) {
      final map = ScheduleModel.toMap(schedule);
      map.remove('id');
      final id = await _db.insert('schedules', map);
      results.add(schedule.copyWith(id: id));
    }

    return results;
  }

  @override
  Future<Schedule> update(Schedule schedule) async {
    final map = ScheduleModel.toMap(schedule);
    await _db.update('schedules', map, 'id = ?', [schedule.id]);
    await _db.delete('schedule_personnel', 'schedule_id = ?', [schedule.id]);
    await _insertSchedulePersonnel(schedule.id!, schedule.personnelIds);
    return schedule;
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete('schedule_personnel', 'schedule_id = ?', [id]);
    await _db.delete('schedules', 'id = ?', [id]);
  }

  @override
  Future<void> deleteByDate(DateTime date) async {
    final schedules = await getByDate(date);
    for (final schedule in schedules) {
      if (schedule.id != null) {
        await delete(schedule.id!);
      }
    }
  }

  @override
  Future<List<Schedule>> getByPersonnelId(
      int personnelId, DateTime start, DateTime end) async {
    final startStr = AppDateUtils.toIsoDate(start);
    final endStr = AppDateUtils.toIsoDate(end);

    final rows = await _db.rawQuery('''
      SELECT s.* FROM schedules s
      INNER JOIN schedule_personnel sp ON s.id = sp.schedule_id
      WHERE sp.personnel_id = ? AND s.date >= ? AND s.date <= ?
      ORDER BY s.date, s.start_time
    ''', [personnelId, startStr, endStr]);

    return rows.map((row) => ScheduleModel.fromMap(row)).toList();
  }

  Future<void> _insertSchedulePersonnel(int scheduleId, List<int> personnelIds) async {
    for (final personnelId in personnelIds) {
      await _db.insert('schedule_personnel', {
        'schedule_id': scheduleId,
        'personnel_id': personnelId,
      });
    }
  }
}