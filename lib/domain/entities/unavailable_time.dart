import 'enums.dart';

class UnavailableTime {
  final int? id;
  final int personnelId;
  final AvailabilityMode mode;
  final DateTime startDatetime;
  final DateTime endDatetime;
  final String reason;
  final bool isRecurring;
  final String? recurringType;
  final List<int> weekdays;
  final DateTime? recurringEndDate;
  final String? template;
  final String? templateParams;
  final DateTime createdAt;

  UnavailableTime({
    this.id,
    required this.personnelId,
    this.mode = AvailabilityMode.unavailable,
    required this.startDatetime,
    required this.endDatetime,
    this.reason = '',
    this.isRecurring = false,
    this.recurringType,
    this.weekdays = const [],
    this.recurringEndDate,
    this.template,
    this.templateParams,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  UnavailableTime copyWith({
    int? id,
    int? personnelId,
    AvailabilityMode? mode,
    DateTime? startDatetime,
    DateTime? endDatetime,
    String? reason,
    bool? isRecurring,
    String? recurringType,
    List<int>? weekdays,
    DateTime? recurringEndDate,
    String? template,
    String? templateParams,
    DateTime? createdAt,
  }) {
    return UnavailableTime(
      id: id ?? this.id,
      personnelId: personnelId ?? this.personnelId,
      mode: mode ?? this.mode,
      startDatetime: startDatetime ?? this.startDatetime,
      endDatetime: endDatetime ?? this.endDatetime,
      reason: reason ?? this.reason,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringType: recurringType ?? this.recurringType,
      weekdays: weekdays ?? this.weekdays,
      recurringEndDate: recurringEndDate ?? this.recurringEndDate,
      template: template ?? this.template,
      templateParams: templateParams ?? this.templateParams,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isAvailableOnly => mode == AvailabilityMode.availableOnly;

  bool get isUnavailable => mode == AvailabilityMode.unavailable;

  bool contains(DateTime dateTime) {
    return !dateTime.isBefore(startDatetime) && !dateTime.isAfter(endDatetime);
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'personnelId': personnelId,
        'mode': mode.name,
        'startDatetime': startDatetime.toIso8601String(),
        'endDatetime': endDatetime.toIso8601String(),
        'reason': reason,
        'isRecurring': isRecurring ? 1 : 0,
        if (recurringType != null) 'recurringType': recurringType,
        'weekdays': weekdays,
        if (recurringEndDate != null)
          'recurringEndDate': recurringEndDate!.toIso8601String(),
        if (template != null) 'template': template,
        if (templateParams != null) 'templateParams': templateParams,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UnavailableTime.fromJson(Map<String, dynamic> json) =>
      UnavailableTime(
        id: json['id'] as int?,
        personnelId: json['personnelId'] as int,
        mode: AvailabilityMode.values.firstWhere(
          (e) => e.name == json['mode'],
          orElse: () => AvailabilityMode.unavailable,
        ),
        startDatetime: DateTime.parse(json['startDatetime'] as String),
        endDatetime: DateTime.parse(json['endDatetime'] as String),
        reason: json['reason'] as String? ?? '',
        isRecurring: (json['isRecurring'] as int?) == 1,
        recurringType: json['recurringType'] as String?,
        weekdays: (json['weekdays'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList() ??
            [],
        recurringEndDate: json['recurringEndDate'] != null
            ? DateTime.parse(json['recurringEndDate'] as String)
            : null,
        template: json['template'] as String?,
        templateParams: json['templateParams'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnavailableTime &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}