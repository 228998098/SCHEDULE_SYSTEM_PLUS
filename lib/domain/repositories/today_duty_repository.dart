import '../entities/schedule.dart';
import '../entities/personnel.dart';

class TodayDutySummary {
  final DateTime date;
  final int totalPersonnel;
  final int totalShifts;
  final int filledShifts;
  final int vacantShifts;
  final List<Schedule> schedules;
  final List<Personnel> dutyPersonnel;

  const TodayDutySummary({
    required this.date,
    required this.totalPersonnel,
    required this.totalShifts,
    required this.filledShifts,
    required this.vacantShifts,
    this.schedules = const [],
    this.dutyPersonnel = const [],
  });
}

abstract class TodayDutyRepository {
  Future<TodayDutySummary> getTodaySummary(DateTime date);

  Future<List<Schedule>> getTodaySchedules(DateTime date);

  Future<List<Personnel>> getTodayDutyPersonnel(DateTime date);
}