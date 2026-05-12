import '../entities/schedule.dart';

abstract class ScheduleRepository {
  Future<List<Schedule>> getByDate(DateTime date);

  Future<List<Schedule>> getByDateRange(DateTime start, DateTime end);

  Future<List<Schedule>> getByPostId(int postId, DateTime date);

  Future<Schedule?> getById(int id);

  Future<Schedule> create(Schedule schedule);

  Future<List<Schedule>> createBatch(List<Schedule> schedules);

  Future<Schedule> update(Schedule schedule);

  Future<void> delete(int id);

  Future<void> deleteByDate(DateTime date);

  Future<List<Schedule>> getByPersonnelId(int personnelId, DateTime start, DateTime end);
}