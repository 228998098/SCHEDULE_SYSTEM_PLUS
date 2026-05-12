class SchedulingRules {
  final int? id;
  final int minRestHours;
  final bool avoidConsecutiveShifts;
  final bool avoidOvernightToMorning;
  final bool avoidSameShiftNextDay;
  final double fairnessWeight;
  final int fairnessWindowDays;
  final bool separateDayNightScores;
  final double lunchBreakWeight;
  final double nightShiftWeight;
  final int maxShiftsPerDay;
  final int maxConsecutiveDays;
  final String lunchStartTime;
  final String lunchEndTime;
  final String nightShiftStartTime;
  final String nightShiftEndTime;
  final double fairnessAlertThreshold;
  final double saturdayBonusMultiplier;
  final double sundayBonusMultiplier;
  final DateTime updatedAt;

  SchedulingRules({
    this.id,
    this.minRestHours = 8,
    this.avoidConsecutiveShifts = true,
    this.avoidOvernightToMorning = true,
    this.avoidSameShiftNextDay = true,
    this.fairnessWeight = 1.0,
    this.fairnessWindowDays = 7,
    this.separateDayNightScores = true,
    this.lunchBreakWeight = 1.5,
    this.nightShiftWeight = 2.5,
    this.maxShiftsPerDay = 4,
    this.maxConsecutiveDays = 2,
    this.lunchStartTime = '11:30',
    this.lunchEndTime = '14:00',
    this.nightShiftStartTime = '22:00',
    this.nightShiftEndTime = '06:00',
    this.fairnessAlertThreshold = 2.0,
    this.saturdayBonusMultiplier = 1.2,
    this.sundayBonusMultiplier = 1.5,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  SchedulingRules copyWith({
    int? id,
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
    DateTime? updatedAt,
  }) {
    return SchedulingRules(
      id: id ?? this.id,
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
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'minRestHours': minRestHours,
        'avoidConsecutiveShifts': avoidConsecutiveShifts ? 1 : 0,
        'avoidOvernightToMorning': avoidOvernightToMorning ? 1 : 0,
        'avoidSameShiftNextDay': avoidSameShiftNextDay ? 1 : 0,
        'fairnessWeight': fairnessWeight,
        'fairnessWindowDays': fairnessWindowDays,
        'separateDayNightScores': separateDayNightScores ? 1 : 0,
        'lunchBreakWeight': lunchBreakWeight,
        'nightShiftWeight': nightShiftWeight,
        'maxShiftsPerDay': maxShiftsPerDay,
        'maxConsecutiveDays': maxConsecutiveDays,
        'lunchStartTime': lunchStartTime,
        'lunchEndTime': lunchEndTime,
        'nightShiftStartTime': nightShiftStartTime,
        'nightShiftEndTime': nightShiftEndTime,
        'fairnessAlertThreshold': fairnessAlertThreshold,
        'saturdayBonusMultiplier': saturdayBonusMultiplier,
        'sundayBonusMultiplier': sundayBonusMultiplier,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SchedulingRules.fromJson(Map<String, dynamic> json) =>
      SchedulingRules(
        id: json['id'] as int?,
        minRestHours: json['minRestHours'] as int? ?? 8,
        avoidConsecutiveShifts:
            (json['avoidConsecutiveShifts'] as int?) == 1,
        avoidOvernightToMorning:
            (json['avoidOvernightToMorning'] as int?) == 1,
        avoidSameShiftNextDay:
            (json['avoidSameShiftNextDay'] as int?) == 1,
        fairnessWeight:
            (json['fairnessWeight'] as num?)?.toDouble() ?? 1.0,
        fairnessWindowDays: json['fairnessWindowDays'] as int? ?? 7,
        separateDayNightScores:
            (json['separateDayNightScores'] as int?) == 1,
        lunchBreakWeight:
            (json['lunchBreakWeight'] as num?)?.toDouble() ?? 1.5,
        nightShiftWeight:
            (json['nightShiftWeight'] as num?)?.toDouble() ?? 2.5,
        maxShiftsPerDay: json['maxShiftsPerDay'] as int? ?? 4,
        maxConsecutiveDays: json['maxConsecutiveDays'] as int? ?? 2,
        lunchStartTime: json['lunchStartTime'] as String? ?? '11:30',
        lunchEndTime: json['lunchEndTime'] as String? ?? '14:00',
        nightShiftStartTime:
            json['nightShiftStartTime'] as String? ?? '22:00',
        nightShiftEndTime:
            json['nightShiftEndTime'] as String? ?? '06:00',
        fairnessAlertThreshold:
            (json['fairnessAlertThreshold'] as num?)?.toDouble() ?? 2.0,
        saturdayBonusMultiplier:
            (json['saturdayBonusMultiplier'] as num?)?.toDouble() ?? 1.2,
        sundayBonusMultiplier:
            (json['sundayBonusMultiplier'] as num?)?.toDouble() ?? 1.5,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchedulingRules &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
