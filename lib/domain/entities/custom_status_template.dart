enum ConstraintOperator { equals, notEquals, contains, notContains, inList, notInList }

extension ConstraintOperatorX on ConstraintOperator {
  String get label {
    switch (this) {
      case ConstraintOperator.equals:
        return '等于';
      case ConstraintOperator.notEquals:
        return '不等于';
      case ConstraintOperator.contains:
        return '包含';
      case ConstraintOperator.notContains:
        return '不包含';
      case ConstraintOperator.inList:
        return '在列表中';
      case ConstraintOperator.notInList:
        return '不在列表中';
    }
  }
}

class ConstraintTemplate {
  final String field;
  final ConstraintOperator operator;
  final dynamic value;
  final String? description;

  const ConstraintTemplate({
    required this.field,
    required this.operator,
    required this.value,
    this.description,
  });

  ConstraintTemplate copyWith({
    String? field,
    ConstraintOperator? operator,
    dynamic value,
    String? description,
  }) {
    return ConstraintTemplate(
      field: field ?? this.field,
      operator: operator ?? this.operator,
      value: value ?? this.value,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'field': field,
        'operator': operator.name,
        'value': value,
        if (description != null) 'description': description,
      };

  factory ConstraintTemplate.fromJson(Map<String, dynamic> json) =>
      ConstraintTemplate(
        field: json['field'] as String,
        operator: ConstraintOperator.values.firstWhere(
          (e) => e.name == json['operator'],
          orElse: () => ConstraintOperator.equals,
        ),
        value: json['value'],
        description: json['description'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConstraintTemplate &&
          runtimeType == other.runtimeType &&
          field == other.field &&
          operator == other.operator;

  @override
  int get hashCode => Object.hash(field, operator);
}

class CustomStatusTemplate {
  final int? id;
  final String name;
  final String statusName;
  final List<ConstraintTemplate> constraints;
  final bool enabled;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CustomStatusTemplate({
    this.id,
    required this.name,
    required this.statusName,
    this.constraints = const [],
    this.enabled = true,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  CustomStatusTemplate copyWith({
    int? id,
    String? name,
    String? statusName,
    List<ConstraintTemplate>? constraints,
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomStatusTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      statusName: statusName ?? this.statusName,
      constraints: constraints ?? this.constraints,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'statusName': statusName,
        'constraints': constraints.map((e) => e.toJson()).toList(),
        'enabled': enabled ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  factory CustomStatusTemplate.fromJson(Map<String, dynamic> json) =>
      CustomStatusTemplate(
        id: json['id'] as int?,
        name: json['name'] as String,
        statusName: json['statusName'] as String,
        constraints: (json['constraints'] as List<dynamic>?)
                ?.map((e) => ConstraintTemplate.fromJson(
                    e as Map<String, dynamic>))
                .toList() ??
            [],
        enabled: (json['enabled'] as int?) != 0,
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
      other is CustomStatusTemplate &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
