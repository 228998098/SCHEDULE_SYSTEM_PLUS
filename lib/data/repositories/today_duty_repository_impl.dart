import 'package:collection/collection.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/repositories/today_duty_repository.dart';
import '../datasources/database_helper.dart';
import '../models/personnel_model.dart';
import '../models/schedule_model.dart';

class TodayDutyRepositoryImpl implements TodayDutyRepository {
  final DatabaseHelper _db;

  TodayDutyRepositoryImpl(this._db);

  @override
  Future<TodayDutySummary> getTodaySummary(DateTime date) async {
    final dateStr = AppDateUtils.toIsoDate(date);

    final scheduleRows = await _db.query(
      'schedules',
      where: 'date = ?',
      whereArgs: [dateStr],
    );

    final personnelRows = await _db.query('personnel');
    final totalPersonnel = personnelRows.length;
    final totalShifts = scheduleRows.length;
    final filledShifts = scheduleRows.where((r) {
      final ids = (r['personnel_ids'] as String?) ?? '';
      return ids.isNotEmpty;
    }).length;
    final vacantShifts = totalShifts - filledShifts;

    final personnelIds = <int>{};
    for (final row in scheduleRows) {
      final ids = (row['personnel_ids'] as String?) ?? '';
      for (final idStr in ids.split(',').where((s) => s.isNotEmpty)) {
        personnelIds.add(int.parse(idStr.trim()));
      }
    }

    final personnelList = personnelIds.isEmpty
        ? <Personnel>[]
        : personnelRows
            .where((r) => personnelIds.contains(r['id'] as int))
            .map((r) => PersonnelModel.fromMap(r))
            .toList();

    return TodayDutySummary(
      date: date,
      totalPersonnel: totalPersonnel,
      totalShifts: totalShifts,
      filledShifts: filledShifts,
      vacantShifts: vacantShifts,
      schedules: scheduleRows
          .map((r) => ScheduleModel.fromMap(r))
          .sorted((a, b) => a.startTime.compareTo(b.startTime)),
      dutyPersonnel: personnelList,
    );
  }

  @override
  Future<List<Schedule>> getTodaySchedules(DateTime date) async {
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
  Future<List<Personnel>> getTodayDutyPersonnel(DateTime date) async {
    final dateStr = AppDateUtils.toIsoDate(date);

    final rows = await _db.rawQuery('''
      SELECT DISTINCT p.* FROM personnel p
      INNER JOIN schedule_personnel sp ON p.id = sp.personnel_id
      INNER JOIN schedules s ON sp.schedule_id = s.id
      WHERE s.date = ?
      ORDER BY p.squad, p.name
    ''', [dateStr]);

    return rows.map((row) => PersonnelModel.fromMap(row)).toList();
  }
}