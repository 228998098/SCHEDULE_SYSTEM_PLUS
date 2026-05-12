import '../../domain/entities/rotation_pool.dart';

class RotationPoolModel {
  static RotationPool fromMap(Map<String, dynamic> map) {
    return RotationPool(
      id: map['id'] as int?,
      name: map['name'] as String,
      personnelIds: _parseIntList(map['personnel_ids'] as String?),
      dailyCount: map['daily_count'] as int? ?? 1,
      timeRanges: _parseTimeRanges(map['time_ranges'] as String?),
      enabled: (map['enabled'] as int?) == 1,
      startDate: map['start_date'] != null
          ? DateTime.parse(map['start_date'] as String)
          : null,
      endDate: map['end_date'] != null
          ? DateTime.parse(map['end_date'] as String)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  static Map<String, dynamic> toMap(RotationPool entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'name': entity.name,
      'personnel_ids': entity.personnelIds.join(','),
      'daily_count': entity.dailyCount,
      'time_ranges': _encodeTimeRanges(entity.timeRanges),
      'enabled': entity.enabled ? 1 : 0,
      'start_date': entity.startDate?.toIso8601String(),
      'end_date': entity.endDate?.toIso8601String(),
      'created_at': entity.createdAt.toIso8601String(),
      'updated_at': entity.updatedAt?.toIso8601String(),
    };
  }

  static List<int> _parseIntList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    return raw.split(',').map(int.parse).toList();
  }

  static List<PoolTimeRange> _parseTimeRanges(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    return raw.split(';').map((entry) {
      final parts = entry.split('-');
      return PoolTimeRange(
        startTime: parts[0],
        endTime: parts.length > 1 ? parts[1] : parts[0],
      );
    }).toList();
  }

  static String _encodeTimeRanges(List<PoolTimeRange> ranges) {
    return ranges.map((r) => '${r.startTime}-${r.endTime}').join(';');
  }
}
