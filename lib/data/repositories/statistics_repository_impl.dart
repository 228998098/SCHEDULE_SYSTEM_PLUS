import '../../core/utils/date_utils.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/database_helper.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  final DatabaseHelper _db;

  StatisticsRepositoryImpl(this._db);

  @override
  Future<FairnessStats> getFairnessStats({
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = AppDateUtils.toIsoDate(start);
    final endStr = AppDateUtils.toIsoDate(end);

    final rows = await _db.rawQuery('''
      SELECT sp.personnel_id,
             SUM(CASE WHEN s.is_day_shift = 1 THEN s.score_value ELSE 0 END) as day_score,
             SUM(CASE WHEN s.is_day_shift = 0 THEN s.score_value ELSE 0 END) as night_score,
             COUNT(*) as total_shifts
      FROM schedules s
      INNER JOIN schedule_personnel sp ON s.id = sp.schedule_id
      WHERE s.date >= ? AND s.date <= ?
      GROUP BY sp.personnel_id
    ''', [startStr, endStr]);

    final dayScores = <int, double>{};
    final nightScores = <int, double>{};
    final totalShifts = <int, int>{};

    double totalDay = 0;
    double totalNight = 0;
    int count = 0;

    for (final row in rows) {
      final personnelId = row['personnel_id'] as int;
      final dayScore = (row['day_score'] as num?)?.toDouble() ?? 0.0;
      final nightScore = (row['night_score'] as num?)?.toDouble() ?? 0.0;
      final shifts = (row['total_shifts'] as int?) ?? 0;

      dayScores[personnelId] = dayScore;
      nightScores[personnelId] = nightScore;
      totalShifts[personnelId] = shifts;

      totalDay += dayScore;
      totalNight += nightScore;
      count++;
    }

    final avgDay = count > 0 ? totalDay / count : 0.0;
    final avgNight = count > 0 ? totalNight / count : 0.0;

    double maxDev = 0.0;
    for (final score in dayScores.values) {
      final dev = (score - avgDay).abs();
      if (dev > maxDev) maxDev = dev;
    }
    for (final score in nightScores.values) {
      final dev = (score - avgNight).abs();
      if (dev > maxDev) maxDev = dev;
    }

    return FairnessStats(
      dayScores: dayScores,
      nightScores: nightScores,
      totalShifts: totalShifts,
      averageDayScore: avgDay,
      averageNightScore: avgNight,
      maxDeviation: maxDev,
    );
  }

  @override
  Future<WorkloadStats> getWorkloadStats({
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = AppDateUtils.toIsoDate(start);
    final endStr = AppDateUtils.toIsoDate(end);

    final personnelRows = await _db.rawQuery('''
      SELECT sp.personnel_id, COUNT(*) as shifts, SUM(s.score_value) as scores
      FROM schedules s
      INNER JOIN schedule_personnel sp ON s.id = sp.schedule_id
      WHERE s.date >= ? AND s.date <= ?
      GROUP BY sp.personnel_id
    ''', [startStr, endStr]);

    final postRows = await _db.rawQuery('''
      SELECT post_id, COUNT(*) as shifts
      FROM schedules
      WHERE date >= ? AND date <= ?
      GROUP BY post_id
    ''', [startStr, endStr]);

    return WorkloadStats(
      shiftsByPersonnel: {
        for (final row in personnelRows)
          row['personnel_id'] as int: (row['shifts'] as int?) ?? 0,
      },
      scoresByPersonnel: {
        for (final row in personnelRows)
          row['personnel_id'] as int: (row['scores'] as num?)?.toDouble() ?? 0.0,
      },
      shiftsByPost: {
        for (final row in postRows)
          row['post_id'] as int: (row['shifts'] as int?) ?? 0,
      },
    );
  }

  @override
  Future<Map<String, int>> getShiftDistribution({
    required DateTime start,
    required DateTime end,
  }) async {
    final startStr = AppDateUtils.toIsoDate(start);
    final endStr = AppDateUtils.toIsoDate(end);

    final rows = await _db.rawQuery('''
      SELECT status, COUNT(*) as count
      FROM schedules
      WHERE date >= ? AND date <= ?
      GROUP BY status
    ''', [startStr, endStr]);

    return {
      for (final row in rows) row['status'] as String: (row['count'] as int?) ?? 0,
    };
  }
}