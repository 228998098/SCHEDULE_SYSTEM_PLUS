class PoolTimeRange {
  final String startTime;
  final String endTime;

  const PoolTimeRange({required this.startTime, required this.endTime});

  PoolTimeRange copyWith({String? startTime, String? endTime}) {
    return PoolTimeRange(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toJson() => {
        'startTime': startTime,
        'endTime': endTime,
      };

  factory PoolTimeRange.fromJson(Map<String, dynamic> json) =>
      PoolTimeRange(
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PoolTimeRange &&
          runtimeType == other.runtimeType &&
          startTime == other.startTime &&
          endTime == other.endTime;

  @override
  int get hashCode => Object.hash(startTime, endTime);
}

class RotationPool {
  final int? id;
  final String name;
  final List<int> personnelIds;
  final int dailyCount;
  final List<PoolTimeRange> timeRanges;
  final bool enabled;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  RotationPool({
    this.id,
    required this.name,
    required this.personnelIds,
    required this.dailyCount,
    this.timeRanges = const [],
    this.enabled = true,
    this.startDate,
    this.endDate,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  RotationPool copyWith({
    int? id,
    String? name,
    List<int>? personnelIds,
    int? dailyCount,
    List<PoolTimeRange>? timeRanges,
    bool? enabled,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RotationPool(
      id: id ?? this.id,
      name: name ?? this.name,
      personnelIds: personnelIds ?? this.personnelIds,
      dailyCount: dailyCount ?? this.dailyCount,
      timeRanges: timeRanges ?? this.timeRanges,
      enabled: enabled ?? this.enabled,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'personnelIds': personnelIds,
        'dailyCount': dailyCount,
        'timeRanges': timeRanges.map((e) => e.toJson()).toList(),
        'enabled': enabled,
        if (startDate != null) 'startDate': startDate!.toIso8601String(),
        if (endDate != null) 'endDate': endDate!.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  factory RotationPool.fromJson(Map<String, dynamic> json) => RotationPool(
        id: json['id'] as int?,
        name: json['name'] as String,
        personnelIds: (json['personnelIds'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList() ??
            [],
        dailyCount: json['dailyCount'] as int? ?? 1,
        timeRanges: (json['timeRanges'] as List<dynamic>?)
                ?.map((e) =>
                    PoolTimeRange.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        enabled: (json['enabled'] as bool?) ?? true,
        startDate: json['startDate'] != null
            ? DateTime.parse(json['startDate'] as String)
            : null,
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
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
      other is RotationPool &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
