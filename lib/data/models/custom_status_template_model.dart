import 'dart:convert';
import '../../domain/entities/custom_status_template.dart';

class CustomStatusTemplateModel {
  static CustomStatusTemplate fromMap(Map<String, dynamic> map) {
    return CustomStatusTemplate(
      id: map['id'] as int?,
      name: map['name'] as String,
      statusName: map['status_name'] as String,
      constraints: _decodeConstraints(map['constraints_json'] as String?),
      enabled: (map['enabled'] as int?) != 0,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  static Map<String, dynamic> toMap(CustomStatusTemplate entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'name': entity.name,
      'status_name': entity.statusName,
      'constraints_json': _encodeConstraints(entity.constraints),
      'enabled': entity.enabled ? 1 : 0,
      'created_at': entity.createdAt.toIso8601String(),
      if (entity.updatedAt != null)
        'updated_at': entity.updatedAt!.toIso8601String(),
    };
  }

  static List<ConstraintTemplate> _decodeConstraints(String? json) {
    if (json == null || json.isEmpty) return [];
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return list
          .map((e) =>
              ConstraintTemplate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _encodeConstraints(List<ConstraintTemplate> constraints) {
    return jsonEncode(constraints.map((e) => e.toJson()).toList());
  }
}
