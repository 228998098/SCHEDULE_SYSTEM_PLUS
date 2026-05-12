import '../../core/utils/date_utils.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/schedule.dart';

class ScheduleModel {
  static Schedule fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      startTime: DateTime.parse(map['start_time'] as String),
      endTime: DateTime.parse(map['end_time'] as String),
      postId: map['post_id'] as int,
      personnelIds: _parseIntList(map['personnel_ids'] as String?),
      status: ShiftStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ShiftStatus.scheduled,
      ),
      isDayShift: (map['is_day_shift'] as int?) == 1,
      scoreValue: (map['score_value'] as num?)?.toDouble() ?? 1.0,
      modificationNote: map['modification_note'] as String?,
      modifiedBy: map['modified_by'] as int?,
      modifiedAt: map['modified_at'] != null
          ? DateTime.parse(map['modified_at'] as String)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  static Map<String, dynamic> toMap(Schedule entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'date': AppDateUtils.toIsoDate(entity.date),
      'start_time': entity.startTime.toIso8601String(),
      'end_time': entity.endTime.toIso8601String(),
      'post_id': entity.postId,
      'personnel_ids': entity.personnelIds.join(','),
      'status': entity.status.name,
      'is_day_shift': entity.isDayShift ? 1 : 0,
      'score_value': entity.scoreValue,
      'modification_note': entity.modificationNote,
      'modified_by': entity.modifiedBy,
      'modified_at':
          entity.modifiedAt?.toIso8601String(),
      'created_at': entity.createdAt.toIso8601String(),
    };
  }

  static List<int> _parseIntList(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',').map((e) => int.parse(e.trim())).toList();
  }
}