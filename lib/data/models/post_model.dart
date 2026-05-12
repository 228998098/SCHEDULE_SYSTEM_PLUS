import 'dart:convert';
import '../../domain/entities/enums.dart';
import '../../domain/entities/post.dart';

class PostModel {
  static Post fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'] as int?,
      name: map['name'] as String,
      requiredPersonnel: map['required_personnel'] as int? ?? 1,
      matchMode: PostMatchMode.values.firstWhere(
        (e) => e.name == map['match_mode'],
        orElse: () => PostMatchMode.rank,
      ),
      rankRequirements: _parseStringList(map['rank_requirements'] as String?),
      positions: _parsePositions(map['positions'] as String?),
      requireDifferentRanks: (map['require_different_ranks'] as int?) == 1,
      scoreWeight: (map['score_weight'] as num?)?.toDouble() ?? 1.0,
      isRequired: (map['is_required'] as int?) != 0,
      shiftConfigMode: ShiftConfigMode.values.firstWhere(
        (e) => e.name == map['shift_config_mode'],
        orElse: () => ShiftConfigMode.evenDistribution,
      ),
      shiftsPerDay: map['shifts_per_day'] as int?,
      shiftDurationMinutes: map['shift_duration_minutes'] as int?,
      dayStartTime: map['day_start_time'] as String?,
      customShiftSlots: _parseCustomSlots(map['custom_shift_slots'] as String?),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  static Map<String, dynamic> toMap(Post entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'name': entity.name,
      'required_personnel': entity.requiredPersonnel,
      'match_mode': entity.matchMode.name,
      'rank_requirements': entity.rankRequirements.join(','),
      'positions': jsonEncode(entity.positions.map((p) => p.toJson()).toList()),
      'require_different_ranks': entity.requireDifferentRanks ? 1 : 0,
      'score_weight': entity.scoreWeight,
      'is_required': entity.isRequired ? 1 : 0,
      'shift_config_mode': entity.shiftConfigMode.name,
      'shifts_per_day': entity.shiftsPerDay,
      'shift_duration_minutes': entity.shiftDurationMinutes,
      'day_start_time': entity.dayStartTime,
      'custom_shift_slots':
          jsonEncode(entity.customShiftSlots.map((s) => s.toJson()).toList()),
      'created_at': entity.createdAt.toIso8601String(),
      if (entity.updatedAt != null)
        'updated_at': entity.updatedAt!.toIso8601String(),
    };
  }

  static List<String> _parseStringList(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  static List<Position> _parsePositions(String? value) {
    if (value == null || value.isEmpty) return [];
    try {
      final list = jsonDecode(value) as List<dynamic>;
      return list.map((e) => Position.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static List<CustomShiftSlot> _parseCustomSlots(String? value) {
    if (value == null || value.isEmpty) return [];
    try {
      final list = jsonDecode(value) as List<dynamic>;
      return list.map((e) => CustomShiftSlot.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }
}