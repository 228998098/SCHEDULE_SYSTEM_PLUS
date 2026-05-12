import 'enums.dart';
import 'unavailable_time.dart';

class FixedShiftPeriod {
  final String startTime;
  final String endTime;
  final String label;

  const FixedShiftPeriod({
    required this.startTime,
    required this.endTime,
    required this.label,
  });

  FixedShiftPeriod copyWith({
    String? startTime,
    String? endTime,
    String? label,
  }) {
    return FixedShiftPeriod(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
        'startTime': startTime,
        'endTime': endTime,
        'label': label,
      };

  factory FixedShiftPeriod.fromJson(Map<String, dynamic> json) =>
      FixedShiftPeriod(
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        label: json['label'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FixedShiftPeriod &&
          runtimeType == other.runtimeType &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          label == other.label;

  @override
  int get hashCode => Object.hash(startTime, endTime, label);
}

class Personnel {
  final int? id;
  final String name;
  final String rank;
  final String squad;
  final String platoon;
  final PersonnelStatus status;
  final String? customStatusLabel;
  final bool isNewRecruit;
  final int? recruitGraceDays;
  final DateTime? recruitJoinDate;
  final List<String> dutyRoles;
  final List<UnavailableTime> unavailableTimes;
  final List<FixedShiftPeriod> fixedShiftPeriods;
  final double fairnessScoreDay;
  final double fairnessScoreNight;
  final int totalShiftsCount;
  final int effectiveDaysInService;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Personnel({
    this.id,
    required this.name,
    required this.rank,
    required this.squad,
    required this.platoon,
    this.status = PersonnelStatus.active,
    this.customStatusLabel,
    this.isNewRecruit = false,
    this.recruitGraceDays,
    this.recruitJoinDate,
    this.dutyRoles = const [],
    this.unavailableTimes = const [],
    this.fixedShiftPeriods = const [],
    this.fairnessScoreDay = 0.0,
    this.fairnessScoreNight = 0.0,
    this.totalShiftsCount = 0,
    this.effectiveDaysInService = 0,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Personnel copyWith({
    int? id,
    String? name,
    String? rank,
    String? squad,
    String? platoon,
    PersonnelStatus? status,
    String? customStatusLabel,
    bool? isNewRecruit,
    int? recruitGraceDays,
    DateTime? recruitJoinDate,
    List<String>? dutyRoles,
    List<UnavailableTime>? unavailableTimes,
    List<FixedShiftPeriod>? fixedShiftPeriods,
    double? fairnessScoreDay,
    double? fairnessScoreNight,
    int? totalShiftsCount,
    int? effectiveDaysInService,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Personnel(
      id: id ?? this.id,
      name: name ?? this.name,
      rank: rank ?? this.rank,
      squad: squad ?? this.squad,
      platoon: platoon ?? this.platoon,
      status: status ?? this.status,
      customStatusLabel: customStatusLabel ?? this.customStatusLabel,
      isNewRecruit: isNewRecruit ?? this.isNewRecruit,
      recruitGraceDays: recruitGraceDays ?? this.recruitGraceDays,
      recruitJoinDate: recruitJoinDate ?? this.recruitJoinDate,
      dutyRoles: dutyRoles ?? this.dutyRoles,
      unavailableTimes: unavailableTimes ?? this.unavailableTimes,
      fixedShiftPeriods: fixedShiftPeriods ?? this.fixedShiftPeriods,
      fairnessScoreDay: fairnessScoreDay ?? this.fairnessScoreDay,
      fairnessScoreNight: fairnessScoreNight ?? this.fairnessScoreNight,
      totalShiftsCount: totalShiftsCount ?? this.totalShiftsCount,
      effectiveDaysInService:
          effectiveDaysInService ?? this.effectiveDaysInService,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'rank': rank,
        'squad': squad,
        'platoon': platoon,
        'status': status.name,
        if (customStatusLabel != null) 'customStatusLabel': customStatusLabel,
        'isNewRecruit': isNewRecruit ? 1 : 0,
        if (recruitGraceDays != null) 'recruitGraceDays': recruitGraceDays,
        if (recruitJoinDate != null)
          'recruitJoinDate': recruitJoinDate!.toIso8601String(),
        'dutyRoles': dutyRoles,
        'unavailableTimes': unavailableTimes.map((e) => e.toJson()).toList(),
        'fixedShiftPeriods': fixedShiftPeriods.map((e) => e.toJson()).toList(),
        'fairnessScoreDay': fairnessScoreDay,
        'fairnessScoreNight': fairnessScoreNight,
        'totalShiftsCount': totalShiftsCount,
        'effectiveDaysInService': effectiveDaysInService,
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  factory Personnel.fromJson(Map<String, dynamic> json) => Personnel(
        id: json['id'] as int?,
        name: json['name'] as String,
        rank: json['rank'] as String,
        squad: json['squad'] as String,
        platoon: json['platoon'] as String,
        status: PersonnelStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => PersonnelStatus.active,
        ),
        customStatusLabel: json['customStatusLabel'] as String?,
        isNewRecruit: (json['isNewRecruit'] as int?) == 1,
        recruitGraceDays: json['recruitGraceDays'] as int?,
        recruitJoinDate: json['recruitJoinDate'] != null
            ? DateTime.parse(json['recruitJoinDate'] as String)
            : null,
        dutyRoles: (json['dutyRoles'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        unavailableTimes: (json['unavailableTimes'] as List<dynamic>?)
                ?.map((e) =>
                    UnavailableTime.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        fixedShiftPeriods: (json['fixedShiftPeriods'] as List<dynamic>?)
                ?.map((e) =>
                    FixedShiftPeriod.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        fairnessScoreDay:
            (json['fairnessScoreDay'] as num?)?.toDouble() ?? 0.0,
        fairnessScoreNight:
            (json['fairnessScoreNight'] as num?)?.toDouble() ?? 0.0,
        totalShiftsCount: json['totalShiftsCount'] as int? ?? 0,
        effectiveDaysInService:
            json['effectiveDaysInService'] as int? ?? 0,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Personnel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}