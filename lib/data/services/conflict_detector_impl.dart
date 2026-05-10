import '../../domain/entities/conflict_result.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/scheduling_rules.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/services/conflict_detector.dart';

class ConflictDetectorImpl implements ConflictDetector {
  final ScheduleRepository _scheduleRepo;

  final Map<String, Map<int, List<Schedule>>> _dayScheduleCache = {};

  ConflictDetectorImpl({required ScheduleRepository scheduleRepo})
    : _scheduleRepo = scheduleRepo;

  // ===== 缓存管理 =====

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<void> preloadDaySchedules(
      DateTime date, List<int> personnelIds) async {
    final key = _dateKey(date);
    if (_dayScheduleCache.containsKey(key)) return;

    final daySchedules = await _scheduleRepo.getByDate(date);
    final byPersonnel = <int, List<Schedule>>{};
    for (final s in daySchedules) {
      for (final pid in s.personnelIds) {
        byPersonnel.putIfAbsent(pid, () => []).add(s);
      }
    }
    _dayScheduleCache[key] = byPersonnel;

    final prevDate = date.subtract(const Duration(days: 1));
    final prevKey = _dateKey(prevDate);
    if (!_dayScheduleCache.containsKey(prevKey)) {
      final prevSchedules = await _scheduleRepo.getByDate(prevDate);
      final prevByPersonnel = <int, List<Schedule>>{};
      for (final s in prevSchedules) {
        for (final pid in s.personnelIds) {
          prevByPersonnel.putIfAbsent(pid, () => []).add(s);
        }
      }
      _dayScheduleCache[prevKey] = prevByPersonnel;
    }
  }

  @override
  void addDaySchedule(Schedule schedule) {
    if (schedule.personnelIds.isEmpty) return;
    final key = _dateKey(schedule.date);
    _dayScheduleCache.putIfAbsent(key, () => {});
    for (final pid in schedule.personnelIds) {
      _dayScheduleCache[key]!.putIfAbsent(pid, () => []).add(schedule);
    }
  }

  @override
  void clearDayCache(DateTime date) {
    _dayScheduleCache.remove(_dateKey(date));
  }

  @override
  void clearAllCache() {
    _dayScheduleCache.clear();
  }

  List<Schedule> _getPersonnelSchedules(int pid, DateTime date) {
    final key = _dateKey(date);
    return _dayScheduleCache[key]?[pid] ?? [];
  }

  // ===== 约束检测 =====

  @override
  Future<bool> hasUnavailableTimeConflict(
    Personnel person,
    DateTime scheduleStart,
    DateTime scheduleEnd,
  ) async {
    for (final ut in person.unavailableTimes) {
      if (ut.mode == AvailabilityMode.unavailable) {
        if (_timeRangesOverlap(
            ut.startDatetime, ut.endDatetime, scheduleStart, scheduleEnd)) {
          return true;
        }
      }
      if (ut.mode == AvailabilityMode.availableOnly) {
        if (!_isWithinRange(ut.startDatetime, ut.endDatetime, scheduleStart) ||
            !_isWithinRange(ut.startDatetime, ut.endDatetime, scheduleEnd)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Future<bool> exceedsMaxShiftsPerDay(
    Personnel person,
    DateTime date,
    SchedulingRules rules,
  ) async {
    final schedules = _getPersonnelSchedules(person.id ?? 0, date);
    const defaultMaxShifts = 4;
    return schedules.length >= defaultMaxShifts;
  }

  @override
  Future<bool> hasInsufficientRest(
    Personnel person,
    DateTime scheduleStart,
    SchedulingRules rules,
  ) async {
    final todaySchedules =
        _getPersonnelSchedules(person.id ?? 0, scheduleStart);
    final prevDate = scheduleStart.subtract(const Duration(days: 1));
    final prevSchedules =
        _getPersonnelSchedules(person.id ?? 0, prevDate);
    final allSchedules = [...todaySchedules, ...prevSchedules];

    const hardMinRestMinutes = 30;
    final minRestMinutes = rules.minRestHours * 60;

    for (final s in allSchedules) {
      final minutesSinceLast =
          scheduleStart.difference(s.endTime).inMinutes;

      if (minutesSinceLast >= 0 && minutesSinceLast < hardMinRestMinutes) {
        return true;
      }
      if (minutesSinceLast >= 0 && minutesSinceLast < minRestMinutes) {
        return true;
      }

      final minutesUntilNext =
          s.startTime.difference(scheduleStart).inMinutes;
      if (minutesUntilNext >= 0 && minutesUntilNext < hardMinRestMinutes) {
        return true;
      }
      if (minutesUntilNext >= 0 && minutesUntilNext < minRestMinutes) {
        return true;
      }
    }

    return false;
  }

  @override
  bool meetsRankRequirement(Personnel person, Post post,
      {int? positionIndex}) {
    if (post.rankRequirements.isEmpty && post.positions.isEmpty) {
      return true;
    }

    if (positionIndex != null &&
        positionIndex < post.rankRequirements.length) {
      return person.rank == post.rankRequirements[positionIndex];
    }

    if (post.rankRequirements.isNotEmpty) {
      return post.rankRequirements.contains(person.rank);
    }

    return post.positions.any((pos) =>
        pos.allowedRanks.isEmpty || pos.allowedRanks.contains(person.rank));
  }

  @override
  bool meetsDutyRoleRequirement(Personnel person, Position position) {
    if (person.dutyRoles.isEmpty) return false;
    return person.dutyRoles.contains(position.name);
  }

  @override
  Future<ConflictResult> detectAll({
    required Personnel person,
    required Post post,
    required DateTime scheduleStart,
    required DateTime scheduleEnd,
    required DateTime date,
    required SchedulingRules rules,
  }) async {
    final conflicts = <ConflictType>[];
    final messages = <String>[];

    if (await hasUnavailableTimeConflict(
        person, scheduleStart, scheduleEnd)) {
      conflicts.add(ConflictType.unavailableTime);
      messages.add('${person.name} 在此时段不可值班');
    }

    if (await exceedsMaxShiftsPerDay(person, date, rules)) {
      conflicts.add(ConflictType.maxShiftsPerDay);
      messages.add('${person.name} 当日已达最大班次数');
    }

    if (await hasInsufficientRest(person, scheduleStart, rules)) {
      conflicts.add(ConflictType.insufficientRest);
      messages.add('${person.name} 休息时间不足');
    }

    if (post.matchMode == PostMatchMode.rank) {
      if (!meetsRankRequirement(person, post)) {
        conflicts.add(ConflictType.rankRequirement);
        messages.add('${person.name} 军衔不符合要求');
      }
    } else {
      if (post.positions.isNotEmpty) {
        final hasMatch = post.positions
            .any((pos) => meetsDutyRoleRequirement(person, pos));
        if (!hasMatch) {
          conflicts.add(ConflictType.dutyRoleRequirement);
          messages.add('${person.name} 不具备该哨位所需职责');
        }
      }
    }

    if (conflicts.isEmpty) return ConflictResult.noConflict();
    return ConflictResult.withConflict(
        types: conflicts, message: messages.join('；'));
  }

  @override
  bool hasConsecutiveShiftConflict({
    required int personnelId,
    required DateTime startTime,
    required DateTime endTime,
    required Map<int, List<ShiftSlotInfo>> assignedPersonnel,
  }) {
    final slots = assignedPersonnel[personnelId] ?? [];
    for (final slot in slots) {
      if (_timeRangesOverlap(
          slot.startTime, slot.endTime, startTime, endTime)) {
        return true;
      }
    }
    return false;
  }

  @override
  bool hasSameShiftYesterday({
    required int personnelId,
    required int postId,
    required DateTime date,
    required List<Schedule> recentSchedules,
  }) {
    final yesterday = date.subtract(const Duration(days: 1));
    return recentSchedules.any((s) =>
        s.personnelIds.contains(personnelId) &&
        s.date.year == yesterday.year &&
        s.date.month == yesterday.month &&
        s.date.day == yesterday.day &&
        s.postId == postId);
  }

  @override
  bool hasOvernightToMorningConflict({
    required int personnelId,
    required DateTime scheduleStart,
    required List<Schedule> recentSchedules,
  }) {
    if (scheduleStart.hour >= 6) return false;
    final yesterday = scheduleStart.subtract(const Duration(days: 1));
    return recentSchedules.any((s) =>
        s.personnelIds.contains(personnelId) &&
        s.date.year == yesterday.year &&
        s.date.month == yesterday.month &&
        s.date.day == yesterday.day &&
        !s.isDayShift &&
        s.endTime.hour > 22);
  }

  // ===== 工具方法 =====

  bool _timeRangesOverlap(
      DateTime s1, DateTime e1, DateTime s2, DateTime e2) {
    return s1.isBefore(e2) && s2.isBefore(e1);
  }

  bool _isWithinRange(DateTime rangeStart, DateTime rangeEnd, DateTime point) {
    return !point.isBefore(rangeStart) && !point.isAfter(rangeEnd);
  }
}
