import 'enums.dart';

class Schedule {
  final int? id;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final int postId;
  final List<int> personnelIds;
  final ShiftStatus status;
  final bool isDayShift;
  final double scoreValue;
  final String? modificationNote;
  final int? modifiedBy;
  final DateTime? modifiedAt;
  final DateTime createdAt;

  Schedule({
    this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.postId,
    this.personnelIds = const [],
    this.status = ShiftStatus.scheduled,
    this.isDayShift = true,
    this.scoreValue = 1.0,
    this.modificationNote,
    this.modifiedBy,
    this.modifiedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Schedule copyWith({
    int? id,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    int? postId,
    List<int>? personnelIds,
    ShiftStatus? status,
    bool? isDayShift,
    double? scoreValue,
    String? modificationNote,
    int? modifiedBy,
    DateTime? modifiedAt,
    DateTime? createdAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      postId: postId ?? this.postId,
      personnelIds: personnelIds ?? this.personnelIds,
      status: status ?? this.status,
      isDayShift: isDayShift ?? this.isDayShift,
      scoreValue: scoreValue ?? this.scoreValue,
      modificationNote: modificationNote ?? this.modificationNote,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'date': date.toIso8601String(),
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'postId': postId,
        'personnelIds': personnelIds,
        'status': status.name,
        'isDayShift': isDayShift ? 1 : 0,
        'scoreValue': scoreValue,
        if (modificationNote != null) 'modificationNote': modificationNote,
        if (modifiedBy != null) 'modifiedBy': modifiedBy,
        if (modifiedAt != null) 'modifiedAt': modifiedAt!.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        id: json['id'] as int?,
        date: DateTime.parse(json['date'] as String),
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        postId: json['postId'] as int,
        personnelIds: (json['personnelIds'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList() ??
            [],
        status: ShiftStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ShiftStatus.scheduled,
        ),
        isDayShift: (json['isDayShift'] as int?) == 1,
        scoreValue: (json['scoreValue'] as num?)?.toDouble() ?? 1.0,
        modificationNote: json['modificationNote'] as String?,
        modifiedBy: json['modifiedBy'] as int?,
        modifiedAt: json['modifiedAt'] != null
            ? DateTime.parse(json['modifiedAt'] as String)
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Schedule &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}