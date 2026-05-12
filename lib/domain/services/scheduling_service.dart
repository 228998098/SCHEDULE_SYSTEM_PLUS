import '../entities/personnel.dart';
import '../entities/schedule.dart';

enum SchedulingLevel { greedy, backtracking, extreme }

class SchedulingResult {
  final List<Schedule> schedules;
  final SchedulingLevel levelUsed;
  final List<String> warnings;
  final Map<int, double> dayScoresAfter;
  final Map<int, double> nightScoresAfter;
  final DateTime generatedAt;
  final Duration elapsedTime;

  SchedulingResult({
    required this.schedules,
    required this.levelUsed,
    this.warnings = const [],
    required this.dayScoresAfter,
    required this.nightScoresAfter,
    DateTime? generatedAt,
    this.elapsedTime = Duration.zero,
  }) : generatedAt = generatedAt ?? DateTime.now();

  @override
  String toString() =>
      'SchedulingResult(level: ${levelUsed.name}, schedules: ${schedules.length}, warnings: ${warnings.length})';
}

class AutoScheduleResult {
  final List<DailyScheduleSummary> dailySummaries;
  final int totalSchedules;
  final List<String> warnings;
  final DateTime generatedAt;
  final Duration elapsedTime;

  AutoScheduleResult({
    required this.dailySummaries,
    this.totalSchedules = 0,
    this.warnings = const [],
    DateTime? generatedAt,
    this.elapsedTime = Duration.zero,
  }) : generatedAt = generatedAt ?? DateTime.now();

  @override
  String toString() =>
      'AutoScheduleResult(days: ${dailySummaries.length}, total: $totalSchedules)';
}

class DailyScheduleSummary {
  final DateTime date;
  final int scheduleCount;
  final SchedulingLevel levelUsed;
  final List<String> warnings;

  const DailyScheduleSummary({
    required this.date,
    this.scheduleCount = 0,
    this.levelUsed = SchedulingLevel.greedy,
    this.warnings = const [],
  });
}

class FairnessAlert {
  final int personnelId;
  final String personnelName;
  final double dayScore;
  final double nightScore;
  final double combinedScore;
  final double threshold;

  const FairnessAlert({
    required this.personnelId,
    required this.personnelName,
    this.dayScore = 0,
    this.nightScore = 0,
    this.combinedScore = 0,
    this.threshold = 2.0,
  });

  @override
  String toString() =>
      'FairnessAlert($personnelName: day=$dayScore night=$nightScore > $threshold)';
}

abstract class SchedulingService {
  Future<SchedulingResult> generateSchedule({
    required DateTime date,
    required List<int> postIds,
    SchedulingRulesOverrides? overrides,
  });

  Future<AutoScheduleResult> autoSchedule({
    required DateTime startDate,
    required DateTime endDate,
    required List<int> postIds,
    SchedulingRulesOverrides? overrides,
  });

  Future<List<int>> getCandidatesForShift({
    required int postId,
    required DateTime startTime,
    required DateTime endTime,
    required DateTime date,
  });

  Future<SchedulingValidation> validateSchedule({
    required DateTime date,
    required List<int> scheduleIds,
  });

  Future<Map<int, double>> getFairnessScores({
    required bool isDayShift,
  });

  Future<Map<int, int>> getConsecutiveDaysMap({
    required DateTime date,
  });

  Future<List<Personnel>> recommendSubstitutes({
    required int scheduleId,
    required int replacedPersonnelId,
  });

  Future<List<FairnessAlert>> getFairnessAlerts();
}

class SchedulingRulesOverrides {
  final int? minRestHours;
  final bool? avoidConsecutiveShifts;
  final bool? avoidOvernightToMorning;
  final bool? avoidSameShiftNextDay;
  final double? fairnessWeight;
  final int? fairnessWindowDays;
  final bool? separateDayNightScores;
  final double? lunchBreakWeight;
  final double? nightShiftWeight;
  final int? maxShiftsPerDay;
  final int? maxConsecutiveDays;
  final String? lunchStartTime;
  final String? lunchEndTime;
  final String? nightShiftStartTime;
  final String? nightShiftEndTime;
  final double? fairnessAlertThreshold;
  final double? saturdayBonusMultiplier;
  final double? sundayBonusMultiplier;

  const SchedulingRulesOverrides({
    this.minRestHours,
    this.avoidConsecutiveShifts,
    this.avoidOvernightToMorning,
    this.avoidSameShiftNextDay,
    this.fairnessWeight,
    this.fairnessWindowDays,
    this.separateDayNightScores,
    this.lunchBreakWeight,
    this.nightShiftWeight,
    this.maxShiftsPerDay,
    this.maxConsecutiveDays,
    this.lunchStartTime,
    this.lunchEndTime,
    this.nightShiftStartTime,
    this.nightShiftEndTime,
    this.fairnessAlertThreshold,
    this.saturdayBonusMultiplier,
    this.sundayBonusMultiplier,
  });

  SchedulingRulesOverrides copyWith({
    int? minRestHours,
    bool? avoidConsecutiveShifts,
    bool? avoidOvernightToMorning,
    bool? avoidSameShiftNextDay,
    double? fairnessWeight,
    int? fairnessWindowDays,
    bool? separateDayNightScores,
    double? lunchBreakWeight,
    double? nightShiftWeight,
    int? maxShiftsPerDay,
    int? maxConsecutiveDays,
    String? lunchStartTime,
    String? lunchEndTime,
    String? nightShiftStartTime,
    String? nightShiftEndTime,
    double? fairnessAlertThreshold,
    double? saturdayBonusMultiplier,
    double? sundayBonusMultiplier,
  }) {
    return SchedulingRulesOverrides(
      minRestHours: minRestHours ?? this.minRestHours,
      avoidConsecutiveShifts:
          avoidConsecutiveShifts ?? this.avoidConsecutiveShifts,
      avoidOvernightToMorning:
          avoidOvernightToMorning ?? this.avoidOvernightToMorning,
      avoidSameShiftNextDay:
          avoidSameShiftNextDay ?? this.avoidSameShiftNextDay,
      fairnessWeight: fairnessWeight ?? this.fairnessWeight,
      fairnessWindowDays: fairnessWindowDays ?? this.fairnessWindowDays,
      separateDayNightScores:
          separateDayNightScores ?? this.separateDayNightScores,
      lunchBreakWeight: lunchBreakWeight ?? this.lunchBreakWeight,
      nightShiftWeight: nightShiftWeight ?? this.nightShiftWeight,
      maxShiftsPerDay: maxShiftsPerDay ?? this.maxShiftsPerDay,
      maxConsecutiveDays: maxConsecutiveDays ?? this.maxConsecutiveDays,
      lunchStartTime: lunchStartTime ?? this.lunchStartTime,
      lunchEndTime: lunchEndTime ?? this.lunchEndTime,
      nightShiftStartTime: nightShiftStartTime ?? this.nightShiftStartTime,
      nightShiftEndTime: nightShiftEndTime ?? this.nightShiftEndTime,
      fairnessAlertThreshold:
          fairnessAlertThreshold ?? this.fairnessAlertThreshold,
      saturdayBonusMultiplier:
          saturdayBonusMultiplier ?? this.saturdayBonusMultiplier,
      sundayBonusMultiplier:
          sundayBonusMultiplier ?? this.sundayBonusMultiplier,
    );
  }
}

class SchedulingValidation {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final Map<int, List<String>> scheduleErrors;

  const SchedulingValidation({
    required this.isValid,
    this.errors = const [],
    this.warnings = const [],
    this.scheduleErrors = const {},
  });
}
