import 'package:flutter/foundation.dart';
import '../entities/personnel.dart';
import '../entities/post.dart';
import '../entities/schedule.dart';
import '../entities/scheduling_rules.dart';
import '../entities/conflict_result.dart';

abstract class ConflictDetector {
  Future<void> preloadDaySchedules(DateTime date, List<int> personnelIds);

  void addDaySchedule(Schedule schedule);

  void clearDayCache(DateTime date);

  void clearAllCache();

  Future<bool> hasUnavailableTimeConflict(
    Personnel person,
    DateTime scheduleStart,
    DateTime scheduleEnd,
  );

  Future<bool> exceedsMaxShiftsPerDay(
    Personnel person,
    DateTime date,
    SchedulingRules rules,
  );

  Future<bool> hasInsufficientRest(
    Personnel person,
    DateTime scheduleStart,
    SchedulingRules rules,
  );

  bool meetsRankRequirement(Personnel person, Post post, {int? positionIndex});

  bool meetsDutyRoleRequirement(Personnel person, Position position);

  Future<ConflictResult> detectAll({
    required Personnel person,
    required Post post,
    required DateTime scheduleStart,
    required DateTime scheduleEnd,
    required DateTime date,
    required SchedulingRules rules,
  });

  bool hasConsecutiveShiftConflict({
    required int personnelId,
    required DateTime startTime,
    required DateTime endTime,
    required Map<int, List<ShiftSlotInfo>> assignedPersonnel,
  });

  bool hasSameShiftYesterday({
    required int personnelId,
    required int postId,
    required DateTime date,
    required List<Schedule> recentSchedules,
  });

  bool hasOvernightToMorningConflict({
    required int personnelId,
    required DateTime scheduleStart,
    required List<Schedule> recentSchedules,
  });
}

@immutable
class ShiftSlotInfo {
  final int postId;
  final DateTime startTime;
  final DateTime endTime;

  const ShiftSlotInfo({
    required this.postId,
    required this.startTime,
    required this.endTime,
  });
}
