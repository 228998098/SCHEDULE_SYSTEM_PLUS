import 'enums.dart';

class SwapRequest {
  final int? id;
  final int requesterId;
  final int targetPersonId;
  final int scheduleId;
  final int targetScheduleId;
  final String reason;
  final SwapRequestStatus status;
  final int? approvedBy;
  final DateTime? approvedAt;
  final String? rejectReason;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SwapRequest({
    this.id,
    required this.requesterId,
    required this.targetPersonId,
    required this.scheduleId,
    required this.targetScheduleId,
    this.reason = '',
    this.status = SwapRequestStatus.pending,
    this.approvedBy,
    this.approvedAt,
    this.rejectReason,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  SwapRequest copyWith({
    int? id,
    int? requesterId,
    int? targetPersonId,
    int? scheduleId,
    int? targetScheduleId,
    String? reason,
    SwapRequestStatus? status,
    int? approvedBy,
    DateTime? approvedAt,
    String? rejectReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SwapRequest(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      targetPersonId: targetPersonId ?? this.targetPersonId,
      scheduleId: scheduleId ?? this.scheduleId,
      targetScheduleId: targetScheduleId ?? this.targetScheduleId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectReason: rejectReason ?? this.rejectReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'requesterId': requesterId,
        'targetPersonId': targetPersonId,
        'scheduleId': scheduleId,
        'targetScheduleId': targetScheduleId,
        'reason': reason,
        'status': status.name,
        if (approvedBy != null) 'approvedBy': approvedBy,
        if (approvedAt != null) 'approvedAt': approvedAt!.toIso8601String(),
        if (rejectReason != null) 'rejectReason': rejectReason,
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  factory SwapRequest.fromJson(Map<String, dynamic> json) => SwapRequest(
        id: json['id'] as int?,
        requesterId: json['requesterId'] as int,
        targetPersonId: json['targetPersonId'] as int,
        scheduleId: json['scheduleId'] as int,
        targetScheduleId: json['targetScheduleId'] as int,
        reason: json['reason'] as String? ?? '',
        status: SwapRequestStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => SwapRequestStatus.pending,
        ),
        approvedBy: json['approvedBy'] as int?,
        approvedAt: json['approvedAt'] != null
            ? DateTime.parse(json['approvedAt'] as String)
            : null,
        rejectReason: json['rejectReason'] as String?,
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
      other is SwapRequest &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}