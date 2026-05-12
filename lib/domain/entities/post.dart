import 'enums.dart';

class Position {
  final int id;
  final String name;
  final int requiredCount;
  final List<String> allowedRanks;

  const Position({
    required this.id,
    required this.name,
    this.requiredCount = 1,
    this.allowedRanks = const [],
  });

  Position copyWith({
    int? id,
    String? name,
    int? requiredCount,
    List<String>? allowedRanks,
  }) {
    return Position(
      id: id ?? this.id,
      name: name ?? this.name,
      requiredCount: requiredCount ?? this.requiredCount,
      allowedRanks: allowedRanks ?? this.allowedRanks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'requiredCount': requiredCount,
        'allowedRanks': allowedRanks,
      };

  factory Position.fromJson(Map<String, dynamic> json) => Position(
        id: json['id'] as int,
        name: json['name'] as String,
        requiredCount: json['requiredCount'] as int? ?? 1,
        allowedRanks: (json['allowedRanks'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class CustomShiftSlot {
  final String label;
  final String startTime;
  final String endTime;
  final int requiredPersonnel;
  final bool affectsLunch;
  final bool affectsRest;

  const CustomShiftSlot({
    required this.label,
    required this.startTime,
    required this.endTime,
    this.requiredPersonnel = 1,
    this.affectsLunch = false,
    this.affectsRest = false,
  });

  CustomShiftSlot copyWith({
    String? label,
    String? startTime,
    String? endTime,
    int? requiredPersonnel,
    bool? affectsLunch,
    bool? affectsRest,
  }) {
    return CustomShiftSlot(
      label: label ?? this.label,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      requiredPersonnel: requiredPersonnel ?? this.requiredPersonnel,
      affectsLunch: affectsLunch ?? this.affectsLunch,
      affectsRest: affectsRest ?? this.affectsRest,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'startTime': startTime,
        'endTime': endTime,
        'requiredPersonnel': requiredPersonnel,
        'affectsLunch': affectsLunch ? 1 : 0,
        'affectsRest': affectsRest ? 1 : 0,
      };

  factory CustomShiftSlot.fromJson(Map<String, dynamic> json) =>
      CustomShiftSlot(
        label: json['label'] as String,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        requiredPersonnel: json['requiredPersonnel'] as int? ?? 1,
        affectsLunch: (json['affectsLunch'] as int?) == 1,
        affectsRest: (json['affectsRest'] as int?) == 1,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomShiftSlot &&
          runtimeType == other.runtimeType &&
          label == other.label;

  @override
  int get hashCode => label.hashCode;
}

class Post {
  final int? id;
  final String name;
  final int requiredPersonnel;
  final PostMatchMode matchMode;
  final List<String> rankRequirements;
  final List<Position> positions;
  final bool requireDifferentRanks;
  final double scoreWeight;
  final bool isRequired;
  final ShiftConfigMode shiftConfigMode;
  final int? shiftsPerDay;
  final int? shiftDurationMinutes;
  final String? dayStartTime;
  final List<CustomShiftSlot> customShiftSlots;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Post({
    this.id,
    required this.name,
    this.requiredPersonnel = 1,
    this.matchMode = PostMatchMode.rank,
    this.rankRequirements = const [],
    this.positions = const [],
    this.requireDifferentRanks = false,
    this.scoreWeight = 1.0,
    this.isRequired = true,
    this.shiftConfigMode = ShiftConfigMode.evenDistribution,
    this.shiftsPerDay,
    this.shiftDurationMinutes,
    this.dayStartTime,
    this.customShiftSlots = const [],
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Post copyWith({
    int? id,
    String? name,
    int? requiredPersonnel,
    PostMatchMode? matchMode,
    List<String>? rankRequirements,
    List<Position>? positions,
    bool? requireDifferentRanks,
    double? scoreWeight,
    bool? isRequired,
    ShiftConfigMode? shiftConfigMode,
    int? shiftsPerDay,
    int? shiftDurationMinutes,
    String? dayStartTime,
    List<CustomShiftSlot>? customShiftSlots,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Post(
      id: id ?? this.id,
      name: name ?? this.name,
      requiredPersonnel: requiredPersonnel ?? this.requiredPersonnel,
      matchMode: matchMode ?? this.matchMode,
      rankRequirements: rankRequirements ?? this.rankRequirements,
      positions: positions ?? this.positions,
      requireDifferentRanks:
          requireDifferentRanks ?? this.requireDifferentRanks,
      scoreWeight: scoreWeight ?? this.scoreWeight,
      isRequired: isRequired ?? this.isRequired,
      shiftConfigMode: shiftConfigMode ?? this.shiftConfigMode,
      shiftsPerDay: shiftsPerDay ?? this.shiftsPerDay,
      shiftDurationMinutes:
          shiftDurationMinutes ?? this.shiftDurationMinutes,
      dayStartTime: dayStartTime ?? this.dayStartTime,
      customShiftSlots: customShiftSlots ?? this.customShiftSlots,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'requiredPersonnel': requiredPersonnel,
        'matchMode': matchMode.name,
        'rankRequirements': rankRequirements,
        'positions': positions.map((e) => e.toJson()).toList(),
        'requireDifferentRanks': requireDifferentRanks ? 1 : 0,
        'scoreWeight': scoreWeight,
        'isRequired': isRequired ? 1 : 0,
        'shiftConfigMode': shiftConfigMode.name,
        if (shiftsPerDay != null) 'shiftsPerDay': shiftsPerDay,
        if (shiftDurationMinutes != null)
          'shiftDurationMinutes': shiftDurationMinutes,
        if (dayStartTime != null) 'dayStartTime': dayStartTime,
        'customShiftSlots': customShiftSlots.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as int?,
        name: json['name'] as String,
        requiredPersonnel: json['requiredPersonnel'] as int? ?? 1,
        matchMode: PostMatchMode.values.firstWhere(
          (e) => e.name == json['matchMode'],
          orElse: () => PostMatchMode.rank,
        ),
        rankRequirements: (json['rankRequirements'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        positions: (json['positions'] as List<dynamic>?)
                ?.map((e) => Position.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        requireDifferentRanks: (json['requireDifferentRanks'] as int?) == 1,
        scoreWeight: (json['scoreWeight'] as num?)?.toDouble() ?? 1.0,
        isRequired: (json['isRequired'] as int?) != 0,
        shiftConfigMode: ShiftConfigMode.values.firstWhere(
          (e) => e.name == json['shiftConfigMode'],
          orElse: () => ShiftConfigMode.evenDistribution,
        ),
        shiftsPerDay: json['shiftsPerDay'] as int?,
        shiftDurationMinutes: json['shiftDurationMinutes'] as int?,
        dayStartTime: json['dayStartTime'] as String?,
        customShiftSlots: (json['customShiftSlots'] as List<dynamic>?)
                ?.map(
                    (e) => CustomShiftSlot.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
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
      other is Post && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}