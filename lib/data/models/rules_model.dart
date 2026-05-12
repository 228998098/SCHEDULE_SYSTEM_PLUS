import '../../domain/entities/scheduling_rules.dart';

class RulesModel {
  static SchedulingRules fromMap(Map<String, dynamic> map) {
    return SchedulingRules(
      id: map['id'] as int?,
      minRestHours: map['min_rest_hours'] as int? ?? 8,
      avoidConsecutiveShifts:
          (map['avoid_consecutive_shifts'] as int?) == 1,
      avoidOvernightToMorning:
          (map['avoid_overnight_to_morning'] as int?) == 1,
      avoidSameShiftNextDay:
          (map['avoid_same_shift_next_day'] as int?) == 1,
      fairnessWeight:
          (map['fairness_weight'] as num?)?.toDouble() ?? 1.0,
      fairnessWindowDays: map['fairness_window_days'] as int? ?? 7,
      separateDayNightScores:
          (map['separate_day_night_scores'] as int?) == 1,
      lunchBreakWeight:
          (map['lunch_break_weight'] as num?)?.toDouble() ?? 1.5,
      nightShiftWeight:
          (map['night_shift_weight'] as num?)?.toDouble() ?? 2.5,
      maxShiftsPerDay: map['max_shifts_per_day'] as int? ?? 4,
      maxConsecutiveDays: map['max_consecutive_days'] as int? ?? 2,
      lunchStartTime: map['lunch_start_time'] as String? ?? '11:30',
      lunchEndTime: map['lunch_end_time'] as String? ?? '14:00',
      nightShiftStartTime:
          map['night_shift_start_time'] as String? ?? '22:00',
      nightShiftEndTime:
          map['night_shift_end_time'] as String? ?? '06:00',
      fairnessAlertThreshold:
          (map['fairness_alert_threshold'] as num?)?.toDouble() ?? 2.0,
      saturdayBonusMultiplier:
          (map['saturday_bonus_multiplier'] as num?)?.toDouble() ?? 1.2,
      sundayBonusMultiplier:
          (map['sunday_bonus_multiplier'] as num?)?.toDouble() ?? 1.5,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : DateTime.now(),
    );
  }

  static Map<String, dynamic> toMap(SchedulingRules entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'min_rest_hours': entity.minRestHours,
      'avoid_consecutive_shifts': entity.avoidConsecutiveShifts ? 1 : 0,
      'avoid_overnight_to_morning': entity.avoidOvernightToMorning ? 1 : 0,
      'avoid_same_shift_next_day': entity.avoidSameShiftNextDay ? 1 : 0,
      'fairness_weight': entity.fairnessWeight,
      'fairness_window_days': entity.fairnessWindowDays,
      'separate_day_night_scores': entity.separateDayNightScores ? 1 : 0,
      'lunch_break_weight': entity.lunchBreakWeight,
      'night_shift_weight': entity.nightShiftWeight,
      'max_shifts_per_day': entity.maxShiftsPerDay,
      'max_consecutive_days': entity.maxConsecutiveDays,
      'lunch_start_time': entity.lunchStartTime,
      'lunch_end_time': entity.lunchEndTime,
      'night_shift_start_time': entity.nightShiftStartTime,
      'night_shift_end_time': entity.nightShiftEndTime,
      'fairness_alert_threshold': entity.fairnessAlertThreshold,
      'saturday_bonus_multiplier': entity.saturdayBonusMultiplier,
      'sunday_bonus_multiplier': entity.sundayBonusMultiplier,
      'updated_at': entity.updatedAt.toIso8601String(),
    };
  }
}
