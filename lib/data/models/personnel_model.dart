import '../../core/utils/date_utils.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/unavailable_time.dart';

class PersonnelModel {
  static Personnel fromMap(Map<String, dynamic> map) {
    return Personnel(
      id: map['id'] as int?,
      name: map['name'] as String,
      rank: map['rank'] as String,
      squad: map['squad'] as String,
      platoon: map['platoon'] as String,
      status: PersonnelStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PersonnelStatus.active,
      ),
      customStatusLabel: map['custom_status_label'] as String?,
      isNewRecruit: (map['is_new_recruit'] as int?) == 1,
      recruitGraceDays: map['recruit_grace_days'] as int?,
      recruitJoinDate: map['recruit_join_date'] != null
          ? AppDateUtils.parseIsoDate(map['recruit_join_date'] as String)
          : null,
      dutyRoles: _parseStringList(map['duty_role_ids'] as String?),
      fairnessScoreDay:
          (map['fairness_score_day'] as num?)?.toDouble() ?? 0.0,
      fairnessScoreNight:
          (map['fairness_score_night'] as num?)?.toDouble() ?? 0.0,
      totalShiftsCount: map['total_shifts_count'] as int? ?? 0,
      effectiveDaysInService: map['effective_days_in_service'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? AppDateUtils.parseIsoDateTime(map['created_at'] as String)!
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? AppDateUtils.parseIsoDateTime(map['updated_at'] as String)
          : null,
    );
  }

  static Map<String, dynamic> toMap(Personnel entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'name': entity.name,
      'rank': entity.rank,
      'squad': entity.squad,
      'platoon': entity.platoon,
      'status': entity.status.name,
      'custom_status_label': entity.customStatusLabel,
      'is_new_recruit': entity.isNewRecruit ? 1 : 0,
      'recruit_grace_days': entity.recruitGraceDays,
      'recruit_join_date': entity.recruitJoinDate != null
          ? AppDateUtils.toIsoDate(entity.recruitJoinDate!)
          : null,
      'duty_role_ids': _formatStringList(entity.dutyRoles),
      'fairness_score_day': entity.fairnessScoreDay,
      'fairness_score_night': entity.fairnessScoreNight,
      'total_shifts_count': entity.totalShiftsCount,
      'effective_days_in_service': entity.effectiveDaysInService,
      'created_at': AppDateUtils.toIsoDateTime(entity.createdAt),
      'updated_at':
          entity.updatedAt != null ? AppDateUtils.toIsoDateTime(entity.updatedAt!) : null,
    };
  }

  static Personnel fromDatabase(Map<String, dynamic> row, {List<Map<String, dynamic>>? unavailableTimeRows}) {
    final personnel = fromMap(row);
    if (unavailableTimeRows == null || unavailableTimeRows.isEmpty) {
      return personnel;
    }
    final times = unavailableTimeRows
        .map((r) => UnavailableTimeModel.fromMap(r))
        .toList();
    return personnel.copyWith(unavailableTimes: times);
  }

  static List<String> _parseStringList(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  static String _formatStringList(List<String> list) {
    if (list.isEmpty) return '';
    return list.join(',');
  }
}

class UnavailableTimeModel {
  static UnavailableTime fromMap(Map<String, dynamic> map) {
    return UnavailableTime(
      id: map['id'] as int?,
      personnelId: map['personnel_id'] as int,
      mode: AvailabilityMode.values.firstWhere(
        (e) => e.name == map['mode'],
        orElse: () => AvailabilityMode.unavailable,
      ),
      startDatetime: DateTime.parse(map['start_datetime'] as String),
      endDatetime: DateTime.parse(map['end_datetime'] as String),
      reason: map['reason'] as String? ?? '',
      isRecurring: (map['is_recurring'] as int?) == 1,
      recurringType: map['recurring_type'] as String?,
      weekdays: _parseIntList(map['weekdays'] as String?),
      recurringEndDate: map['recurring_end_date'] != null
          ? DateTime.parse(map['recurring_end_date'] as String)
          : null,
      template: map['template'] as String?,
      templateParams: map['template_params'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  static Map<String, dynamic> toMap(UnavailableTime entity) {
    return {
      if (entity.id != null) 'id': entity.id,
      'personnel_id': entity.personnelId,
      'mode': entity.mode.name,
      'start_datetime': entity.startDatetime.toIso8601String(),
      'end_datetime': entity.endDatetime.toIso8601String(),
      'reason': entity.reason,
      'is_recurring': entity.isRecurring ? 1 : 0,
      'recurring_type': entity.recurringType,
      'weekdays': entity.weekdays.join(','),
      'recurring_end_date': entity.recurringEndDate?.toIso8601String(),
      'template': entity.template,
      'template_params': entity.templateParams,
      'created_at': entity.createdAt.toIso8601String(),
    };
  }

  static List<int> _parseIntList(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',').map((e) => int.parse(e.trim())).toList();
  }
}