import 'package:flutter/foundation.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/rotation_pool.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/scheduling_rules.dart';
import '../../domain/repositories/personnel_repository.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/repositories/rotation_pool_repository.dart';
import '../../domain/repositories/rules_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/services/conflict_detector.dart';
import '../../domain/services/fairness_calculator.dart';
import '../../domain/services/scheduling_service.dart';

class _ShiftSlot {
  final int postId;
  final DateTime startTime;
  final DateTime endTime;
  final int requiredPersonnel;
  final bool isDayShift;
  final bool isRequired;
  final double saturdayBonusMultiplier;
  final double sundayBonusMultiplier;

  const _ShiftSlot({
    required this.postId,
    required this.startTime,
    required this.endTime,
    required this.requiredPersonnel,
    required this.isDayShift,
    this.isRequired = true,
    this.saturdayBonusMultiplier = 1.2,
    this.sundayBonusMultiplier = 1.5,
  });

  DateTime get date {
    return DateTime(startTime.year, startTime.month, startTime.day);
  }

  double get scoreValue {
    double baseScore;

    if (!isDayShift) {
      final hasDawn =
          startTime.hour < 6 || (startTime.hour == 6 && startTime.minute == 0);
      baseScore = hasDawn ? 3.25 : 2.5;
    } else {
      final hasLunch = startTime.hour >= 11 &&
          startTime.hour < 14 &&
          endTime.hour >= 11 &&
          endTime.hour <= 18;
      baseScore = hasLunch ? 1.5 : 1.0;
    }

    final weekday = date.weekday;
    if (weekday == DateTime.saturday) return baseScore * saturdayBonusMultiplier;
    if (weekday == DateTime.sunday) return baseScore * sundayBonusMultiplier;
    return baseScore;
  }
}

class SchedulingServiceImpl implements SchedulingService {
  final PersonnelRepository _personnelRepo;
  final PostRepository _postRepo;
  final ScheduleRepository _scheduleRepo;
  final RulesRepository _rulesRepo;
  final FairnessCalculator _calculator;
  final ConflictDetector _conflictDetector;
  final RotationPoolRepository? _rotationPoolRepo;

  SchedulingServiceImpl({
    required PersonnelRepository personnelRepo,
    required PostRepository postRepo,
    required ScheduleRepository scheduleRepo,
    required RulesRepository rulesRepo,
    required ConflictDetector conflictDetector,
    FairnessCalculator? calculator,
    RotationPoolRepository? rotationPoolRepo,
  })  : _personnelRepo = personnelRepo,
        _postRepo = postRepo,
        _scheduleRepo = scheduleRepo,
        _rulesRepo = rulesRepo,
        _conflictDetector = conflictDetector,
        _calculator = calculator ?? const FairnessCalculator(),
        _rotationPoolRepo = rotationPoolRepo;

  Map<int, List<PoolTimeRange>> _activePoolPersonnel = {};
  List<RotationPool> _pools = [];
  Map<int, Map<int, int>> _poolSelectionCounts = {};

  @override
  Future<SchedulingResult> generateSchedule({
    required DateTime date,
    required List<int> postIds,
    SchedulingRulesOverrides? overrides,
  }) async {
    final sw = Stopwatch()..start();
    final warnings = <String>[];
    SchedulingLevel levelUsed = SchedulingLevel.greedy;

    final personnel = await _personnelRepo.getAll();
    final posts = await _postRepo.getAll();
    final rules = await _rulesRepo.get();
    final effectiveRules = _applyOverrides(
      rules ?? SchedulingRules(),
      overrides,
    );

    final targetPosts = posts.where((p) => postIds.contains(p.id)).toList();
    if (targetPosts.isEmpty) {
      sw.stop();
      return SchedulingResult(
        schedules: const [],
        levelUsed: levelUsed,
        warnings: ['没有找到目标哨位'],
        dayScoresAfter: const {},
        nightScoresAfter: const {},
        elapsedTime: sw.elapsed,
      );
    }

    final activePersonnel =
        personnel.where((p) => p.status == PersonnelStatus.active).toList();

    final personnelIds = activePersonnel.map((p) => p.id!).toList();
    await _conflictDetector.preloadDaySchedules(date, personnelIds);

    final poolRepo = _rotationPoolRepo;
    if (poolRepo != null) {
      _pools = await poolRepo.getEnabled();
      _computeDailyPoolSelections(date, activePersonnel);
    }

    final postsById = {for (final p in posts.where((p) => p.id != null)) p.id!: p};
    final shifts = _generateShiftSlots(date, targetPosts,
      saturdayBonusMultiplier: effectiveRules.saturdayBonusMultiplier,
      sundayBonusMultiplier: effectiveRules.sundayBonusMultiplier,
    );
    if (shifts.isEmpty) {
      sw.stop();
      return SchedulingResult(
        schedules: const [],
        levelUsed: levelUsed,
        warnings: ['没有生成任何排班时段'],
        dayScoresAfter: const {},
        nightScoresAfter: const {},
        elapsedTime: sw.elapsed,
      );
    }

    final timeGrouped = <String, List<_ShiftSlot>>{};
    for (final slot in shifts) {
      final key = '${_fmtHm(slot.startTime)}-${_fmtHm(slot.endTime)}';
      timeGrouped.putIfAbsent(key, () => []).add(slot);
    }

    final historyStart = date.subtract(
      Duration(days: effectiveRules.fairnessWindowDays),
    );
    final historyEnd = date;
    final recentSchedules =
        await _scheduleRepo.getByDateRange(historyStart, historyEnd);

    final assignedSchedules = <Schedule>[];
    final assignedPersonnel = <int, List<_ShiftSlot>>{};

    final dayScores = _calculator.calculateDayScores(
      activePersonnel,
      recentSchedules: recentSchedules,
    );
    final nightScores = _calculator.calculateNightScores(
      activePersonnel,
      recentSchedules: recentSchedules,
    );

    levelUsed = SchedulingLevel.greedy;
    bool needsBacktracking = false;

    final sortedGroupKeys = timeGrouped.keys.toList()
      ..sort((a, b) {
        final slotsA = timeGrouped[a]!;
        final slotsB = timeGrouped[b]!;
        final aNight = slotsA.any((s) => !s.isDayShift) ? 0 : 1;
        final bNight = slotsB.any((s) => !s.isDayShift) ? 0 : 1;
        if (aNight != bNight) return aNight.compareTo(bNight);
        final aReq = slotsA.any((s) => s.isRequired) ? 0 : 1;
        final bReq = slotsB.any((s) => s.isRequired) ? 0 : 1;
        if (aReq != bReq) return aReq.compareTo(bReq);
        final aTotal =
            slotsA.fold<int>(0, (s, sl) => s + sl.requiredPersonnel);
        final bTotal =
            slotsB.fold<int>(0, (s, sl) => s + sl.requiredPersonnel);
        return bTotal.compareTo(aTotal);
      });

    for (final groupKey in sortedGroupKeys) {
      final groupSlots = timeGrouped[groupKey]!;
      final groupUsedPersonnel = <int>{};

      for (final slot in groupSlots) {
        final post = postsById[slot.postId];
        final fillResult = _fillSlot(
          slot: slot,
          post: post,
          personnel: activePersonnel,
          rules: effectiveRules,
          dayScores: dayScores,
          nightScores: nightScores,
          assignedSchedules: assignedSchedules,
          assignedPersonnel: assignedPersonnel,
          recentSchedules: recentSchedules,
          groupExcludedIds: groupUsedPersonnel,
        );

        if (fillResult.schedules.isNotEmpty) {
          assignedSchedules.addAll(fillResult.schedules);
          for (final s in fillResult.schedules) {
            for (final pid in s.personnelIds) {
              assignedPersonnel.putIfAbsent(pid, () => []).add(slot);
              groupUsedPersonnel.add(pid);
            }
            _conflictDetector.addDaySchedule(s);
          }
          for (final pid
              in fillResult.schedules.expand((s) => s.personnelIds)) {
            final score = slot.scoreValue;
            if (slot.isDayShift) {
              dayScores.update(pid, (v) => v + score, ifAbsent: () => score);
            } else {
              nightScores.update(pid, (v) => v + score, ifAbsent: () => score);
            }
          }
          if (fillResult.warnings.isNotEmpty) {
            warnings.addAll(fillResult.warnings);
          }
          if (fillResult.level == SchedulingLevel.backtracking) {
            needsBacktracking = true;
          }
        } else {
          final btResult = _scheduleGroupWithBacktracking(
            slots: groupSlots,
            postsById: postsById,
            activePersonnel: activePersonnel,
            dayScores: dayScores,
            nightScores: nightScores,
            assignedPersonnel: assignedPersonnel,
          );

          if (btResult.success && btResult.schedules.isNotEmpty) {
            warnings.add('哨位组 $groupKey 使用回溯成功分配');
            needsBacktracking = true;
            assignedSchedules.addAll(btResult.schedules);
            for (final s in btResult.schedules) {
              for (final pid in s.personnelIds) {
                assignedPersonnel.putIfAbsent(pid, () => []).add(slot);
              }
              _conflictDetector.addDaySchedule(s);
            }
            for (final pid
                in btResult.schedules.expand((s) => s.personnelIds)) {
              final score = slot.scoreValue;
              if (slot.isDayShift) {
                dayScores.update(pid, (v) => v + score, ifAbsent: () => score);
              } else {
                nightScores.update(
                    pid, (v) => v + score, ifAbsent: () => score);
              }
            }
            break;
          }

          warnings.add(
            '哨位 ${slot.postId} '
            '${_fmtHm(slot.startTime)} '
            '无可用人员，进入极限模式',
          );
          levelUsed = SchedulingLevel.extreme;

          final extremeResult = _fillSlotExtreme(
            slot: slot,
            post: post,
            personnel: activePersonnel,
            rules: effectiveRules,
            dayScores: dayScores,
            nightScores: nightScores,
            assignedSchedules: assignedSchedules,
            assignedPersonnel: assignedPersonnel,
            recentSchedules: recentSchedules,
          );

          if (extremeResult.schedules.isNotEmpty) {
            assignedSchedules.addAll(extremeResult.schedules);
            for (final s in extremeResult.schedules) {
              for (final pid in s.personnelIds) {
                assignedPersonnel.putIfAbsent(pid, () => []).add(slot);
              }
              _conflictDetector.addDaySchedule(s);
            }
            for (final pid
                in extremeResult.schedules.expand((s) => s.personnelIds)) {
              final score = slot.scoreValue;
              if (slot.isDayShift) {
                dayScores.update(pid, (v) => v + score, ifAbsent: () => score);
              } else {
                nightScores.update(
                    pid, (v) => v + score, ifAbsent: () => score);
              }
            }
            warnings.addAll(extremeResult.warnings);
          } else {
            warnings.add(
              '极限模式下哨位 ${slot.postId} 仍无法填满 — 将强制安排',
            );
            final forcedSchedules = _forceFillSlot(
              slot: slot,
              post: post,
              personnel: activePersonnel,
              dayScores: dayScores,
              nightScores: nightScores,
            );
            assignedSchedules.addAll(forcedSchedules);
          }
        }
      }
    }

    _conflictDetector.clearDayCache(date.subtract(const Duration(days: 2)));

    if (needsBacktracking && levelUsed != SchedulingLevel.extreme) {
      levelUsed = SchedulingLevel.backtracking;
    }

    sw.stop();

    return SchedulingResult(
      schedules: assignedSchedules,
      levelUsed: levelUsed,
      warnings: warnings,
      dayScoresAfter: dayScores,
      nightScoresAfter: nightScores,
      elapsedTime: sw.elapsed,
    );
  }

  @override
  Future<AutoScheduleResult> autoSchedule({
    required DateTime startDate,
    required DateTime endDate,
    required List<int> postIds,
    SchedulingRulesOverrides? overrides,
  }) async {
    final sw = Stopwatch()..start();
    final allWarnings = <String>[];
    final dailySummaries = <DailyScheduleSummary>[];
    var totalCount = 0;

    var currentDate = DateTime(startDate.year, startDate.month, startDate.day);
    final finalDate = DateTime(endDate.year, endDate.month, endDate.day);

    while (!currentDate.isAfter(finalDate)) {
      final dayResult = await generateSchedule(
        date: currentDate,
        postIds: postIds,
        overrides: overrides,
      );

      dailySummaries.add(DailyScheduleSummary(
        date: currentDate,
        scheduleCount: dayResult.schedules.length,
        levelUsed: dayResult.levelUsed,
        warnings: dayResult.warnings,
      ));

      totalCount += dayResult.schedules.length;

      if (dayResult.warnings.isNotEmpty) {
        allWarnings.add('${_fmtDate(currentDate)}: ${dayResult.warnings.join('；')}');
      }

      if (dayResult.schedules.isNotEmpty) {
        try {
          await _scheduleRepo.createBatch(dayResult.schedules);
        } catch (_) {}
      }

      _conflictDetector.clearDayCache(currentDate.subtract(const Duration(days: 2)));

      currentDate = currentDate.add(const Duration(days: 1));
    }

    sw.stop();

    return AutoScheduleResult(
      dailySummaries: dailySummaries,
      totalSchedules: totalCount,
      warnings: allWarnings,
      elapsedTime: sw.elapsed,
    );
  }

  @override
  Future<List<FairnessAlert>> getFairnessAlerts() async {
    final rules = await _rulesRepo.get();
    final effectiveRules = rules ?? SchedulingRules();
    final threshold = effectiveRules.fairnessAlertThreshold;

    final allPersonnel = await _personnelRepo.getAll();
    final cutoff = DateTime.now().subtract(
      Duration(days: effectiveRules.fairnessWindowDays),
    );
    final recentSchedules = await _scheduleRepo.getByDateRange(cutoff, DateTime.now());

    final (:dayScores, :nightScores, :combinedScores) =
        _calculator.calculateAllScores(
      allPersonnel,
      recentSchedules: recentSchedules,
    );

    final alerts = <FairnessAlert>[];
    for (final person in allPersonnel) {
      final id = person.id ?? 0;
      final dayScore = dayScores[id] ?? 0.0;
      final nightScore = nightScores[id] ?? 0.0;

      if (dayScore > threshold || nightScore > threshold) {
        alerts.add(FairnessAlert(
          personnelId: id,
          personnelName: person.name,
          dayScore: dayScore,
          nightScore: nightScore,
          combinedScore: combinedScores[id] ?? 0.0,
          threshold: threshold,
        ));
      }
    }

    return alerts;
  }

  String _fmtDate(DateTime dt) {
    return '${dt.month}/${dt.day}';
  }

  @override
  Future<List<int>> getCandidatesForShift({
    required int postId,
    required DateTime startTime,
    required DateTime endTime,
    required DateTime date,
  }) async {
    final post = await _postRepo.getById(postId);
    if (post == null) return [];

    final activePersonnel = await _personnelRepo.getActive();
    final rules = await _rulesRepo.get();
    final effectiveRules = rules ?? SchedulingRules();

    final slot = _ShiftSlot(
      postId: postId,
      startTime: startTime,
      endTime: endTime,
      requiredPersonnel: post.requiredPersonnel,
      isDayShift: startTime.hour >= 6 && endTime.hour <= 22,
      isRequired: post.isRequired,
      saturdayBonusMultiplier: effectiveRules.saturdayBonusMultiplier,
      sundayBonusMultiplier: effectiveRules.sundayBonusMultiplier,
    );

    final dayScores = <int, double>{};
    final nightScores = <int, double>{};

    final candidates = _getAvailableCandidates(
      slot: slot,
      post: post,
      personnel: activePersonnel,
      rules: effectiveRules,
      dayScores: dayScores,
      nightScores: nightScores,
      assignedPersonnel: const {},
      recentSchedules: const [],
    );

    return candidates.map((c) => c.personnel.id!).toList();
  }

  @override
  Future<SchedulingValidation> validateSchedule({
    required DateTime date,
    required List<int> scheduleIds,
  }) async {
    final errors = <String>[];
    final warnings = <String>[];
    final scheduleErrors = <int, List<String>>{};

    final schedules = <Schedule>[];
    for (final id in scheduleIds) {
      final s = await _scheduleRepo.getById(id);
      if (s == null) {
        errors.add('排班记录 $id 不存在');
      } else {
        schedules.add(s);
      }
    }

    if (errors.isNotEmpty) {
      return SchedulingValidation(
        isValid: false,
        errors: errors,
        scheduleErrors: scheduleErrors,
      );
    }

    final rules = await _rulesRepo.get();
    final effectiveRules = rules ?? SchedulingRules();

    for (final schedule in schedules) {
      final sErrors = <String>[];

      final startOfDay =
          DateTime(date.year, date.month, date.day);
      final endOfDay =
          DateTime(date.year, date.month, date.day, 23, 59, 59);

      final sameDaySchedules = schedules.where((s) =>
          s.startTime.isAfter(startOfDay) &&
          s.startTime.isBefore(endOfDay) &&
          s.id != schedule.id);

      if (effectiveRules.avoidConsecutiveShifts ||
          effectiveRules.avoidSameShiftNextDay ||
          effectiveRules.avoidOvernightToMorning) {
        for (final other in sameDaySchedules) {
          final overlap =
              schedule.personnelIds.toSet().intersection(
                    other.personnelIds.toSet(),
                  );
          if (overlap.isNotEmpty) {
            final gap = schedule.endTime.difference(other.startTime).abs();
            if (gap.inHours < effectiveRules.minRestHours) {
              sErrors.add(
                '人员 ${overlap.join(",")} 休息时间不足 '
                '${effectiveRules.minRestHours}小时 '
                '(实际: ${gap.inHours}h${gap.inMinutes % 60}m)',
              );
            }
          }
        }
      }

      if (schedule.personnelIds.isEmpty) {
        sErrors.add('排班记录 ${schedule.id} 没有分配人员');
      }

      if (sErrors.isNotEmpty) {
        scheduleErrors[schedule.id!] = sErrors;
      }
    }

    final allPersonnel = <int>{};
    for (final s in schedules) {
      allPersonnel.addAll(s.personnelIds);
    }

    final personnelOverload = <int, int>{};
    for (final s in schedules) {
      for (final pid in s.personnelIds) {
        personnelOverload.update(pid, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    for (final entry in personnelOverload.entries) {
      if (entry.value > 4) {
        warnings.add('人员 ${entry.key} 当天排班次数过多 (${entry.value}次)');
      }
    }

    return SchedulingValidation(
      isValid: scheduleErrors.isEmpty && errors.isEmpty,
      errors: errors,
      warnings: warnings,
      scheduleErrors: scheduleErrors,
    );
  }

  @override
  Future<Map<int, double>> getFairnessScores({
    required bool isDayShift,
  }) async {
    final personnel = await _personnelRepo.getAll();
    final rules = await _rulesRepo.get();
    final effectiveRules = rules ?? SchedulingRules();

    final cutoff = DateTime.now().subtract(
      Duration(days: effectiveRules.fairnessWindowDays),
    );
    final recentSchedules = await _scheduleRepo.getByDateRange(cutoff, DateTime.now());

    if (isDayShift) {
      return _calculator.calculateDayScores(
        personnel,
        recentSchedules: recentSchedules,
      );
    } else {
      return _calculator.calculateNightScores(
        personnel,
        recentSchedules: recentSchedules,
      );
    }
  }

  @override
  Future<Map<int, int>> getConsecutiveDaysMap({
    required DateTime date,
  }) async {
    final activePersonnel = await _personnelRepo.getActive();
    final lookbackStart = date.subtract(const Duration(days: 60));
    final recentSchedules = await _scheduleRepo.getByDateRange(lookbackStart, date);

    final result = <int, int>{};
    for (final person in activePersonnel) {
      result[person.id!] = _getConsecutiveDays(
        person.id!,
        date,
        recentSchedules,
      );
    }
    return result;
  }

  @override
  Future<List<Personnel>> recommendSubstitutes({
    required int scheduleId,
    required int replacedPersonnelId,
  }) async {
    final schedule = await _scheduleRepo.getById(scheduleId);
    if (schedule == null) return [];

    final post = await _postRepo.getById(schedule.postId);
    final activePersonnel = await _personnelRepo.getActive();
    final rules = await _rulesRepo.get();
    final effectiveRules = rules ?? SchedulingRules();

    final historyStart = schedule.date.subtract(
      Duration(days: effectiveRules.fairnessWindowDays),
    );
    final recentSchedules = await _scheduleRepo.getByDateRange(historyStart, schedule.date);

    final dayScores = _calculator.calculateDayScores(
      activePersonnel,
      recentSchedules: recentSchedules,
    );
    final nightScores = _calculator.calculateNightScores(
      activePersonnel,
      recentSchedules: recentSchedules,
    );

    final candidates = <_Candidate>[];
    for (final person in activePersonnel) {
      if (person.id == replacedPersonnelId) continue;
      if (schedule.personnelIds.contains(person.id)) continue;

      if (!_canPersonnelWorkAtTime(person, schedule.startTime, schedule.endTime)) {
        continue;
      }

      if (person.isNewRecruit && !_isRecruitReady(person, schedule.date)) {
        continue;
      }

      if (post != null && !_matchesPostRequirements(person, post)) {
        continue;
      }

      if (effectiveRules.avoidSameShiftNextDay &&
          _conflictDetector.hasSameShiftYesterday(
            personnelId: person.id!,
            postId: schedule.postId,
            date: schedule.date,
            recentSchedules: recentSchedules,
          )) {
        continue;
      }

      if (effectiveRules.avoidOvernightToMorning &&
          _conflictDetector.hasOvernightToMorningConflict(
            personnelId: person.id!,
            scheduleStart: schedule.startTime,
            recentSchedules: recentSchedules,
          )) {
        continue;
      }

      final maxConsecutive = effectiveRules.maxConsecutiveDays;
      final consecutiveDays = _getConsecutiveDays(person.id!, schedule.date, recentSchedules);
      if (consecutiveDays >= maxConsecutive) continue;

      final scores = schedule.isDayShift ? dayScores : nightScores;
      final priority = scores[person.id] ?? 0.0;

      candidates.add(_Candidate(personnel: person, priority: priority));
    }

    candidates.sort((a, b) => a.priority.compareTo(b.priority));

    return candidates.take(5).map((c) => c.personnel).toList();
  }

  SchedulingRules _applyOverrides(
    SchedulingRules base,
    SchedulingRulesOverrides? overrides,
  ) {
    if (overrides == null) return base;
    return base.copyWith(
      minRestHours: overrides.minRestHours ?? base.minRestHours,
      avoidConsecutiveShifts:
          overrides.avoidConsecutiveShifts ?? base.avoidConsecutiveShifts,
      avoidOvernightToMorning:
          overrides.avoidOvernightToMorning ?? base.avoidOvernightToMorning,
      avoidSameShiftNextDay:
          overrides.avoidSameShiftNextDay ?? base.avoidSameShiftNextDay,
      fairnessWeight: overrides.fairnessWeight ?? base.fairnessWeight,
      fairnessWindowDays:
          overrides.fairnessWindowDays ?? base.fairnessWindowDays,
      separateDayNightScores:
          overrides.separateDayNightScores ?? base.separateDayNightScores,
      lunchBreakWeight:
          overrides.lunchBreakWeight ?? base.lunchBreakWeight,
      nightShiftWeight:
          overrides.nightShiftWeight ?? base.nightShiftWeight,
      maxShiftsPerDay:
          overrides.maxShiftsPerDay ?? base.maxShiftsPerDay,
      maxConsecutiveDays:
          overrides.maxConsecutiveDays ?? base.maxConsecutiveDays,
      lunchStartTime:
          overrides.lunchStartTime ?? base.lunchStartTime,
      lunchEndTime:
          overrides.lunchEndTime ?? base.lunchEndTime,
      nightShiftStartTime:
          overrides.nightShiftStartTime ?? base.nightShiftStartTime,
      nightShiftEndTime:
          overrides.nightShiftEndTime ?? base.nightShiftEndTime,
      fairnessAlertThreshold:
          overrides.fairnessAlertThreshold ?? base.fairnessAlertThreshold,
      saturdayBonusMultiplier:
          overrides.saturdayBonusMultiplier ?? base.saturdayBonusMultiplier,
      sundayBonusMultiplier:
          overrides.sundayBonusMultiplier ?? base.sundayBonusMultiplier,
    );
  }

  List<_ShiftSlot> _generateShiftSlots(DateTime date, List<Post> posts, {
    required double saturdayBonusMultiplier,
    required double sundayBonusMultiplier,
  }) {
    final slots = <_ShiftSlot>[];

    for (final post in posts) {
      switch (post.shiftConfigMode) {
        case ShiftConfigMode.evenDistribution:
          slots.addAll(_generateEvenSlots(date, post,
            saturdayBonusMultiplier: saturdayBonusMultiplier,
            sundayBonusMultiplier: sundayBonusMultiplier,
          ));
          break;
        case ShiftConfigMode.custom:
          slots.addAll(_generateCustomSlots(date, post,
            saturdayBonusMultiplier: saturdayBonusMultiplier,
            sundayBonusMultiplier: sundayBonusMultiplier,
          ));
          break;
        case ShiftConfigMode.manual:
          break;
      }
    }

    return slots;
  }

  List<_ShiftSlot> _generateEvenSlots(DateTime date, Post post, {
    required double saturdayBonusMultiplier,
    required double sundayBonusMultiplier,
  }) {
    final perDay = post.shiftsPerDay ?? 1;
    final durationMin = post.shiftDurationMinutes ?? 480;

    final baseHour = _parseHour(post.dayStartTime ?? '06:00');
    final startDt =
        DateTime(date.year, date.month, date.day, baseHour, 0);

    final slots = <_ShiftSlot>[];
    for (var i = 0; i < perDay; i++) {
      final slotStart = startDt.add(Duration(minutes: i * durationMin));
      final slotEnd = slotStart.add(Duration(minutes: durationMin));
      slots.add(_ShiftSlot(
        postId: post.id!,
        startTime: slotStart,
        endTime: slotEnd,
        requiredPersonnel: post.requiredPersonnel,
        isDayShift: slotStart.hour >= 6 && slotEnd.hour <= 22,
        isRequired: post.isRequired,
        saturdayBonusMultiplier: saturdayBonusMultiplier,
        sundayBonusMultiplier: sundayBonusMultiplier,
      ));
    }
    return slots;
  }

  List<_ShiftSlot> _generateCustomSlots(DateTime date, Post post, {
    required double saturdayBonusMultiplier,
    required double sundayBonusMultiplier,
  }) {
    return post.customShiftSlots.map((slot) {
      final startParts = slot.startTime.split(':');
      final endParts = slot.endTime.split(':');
      final startDt = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(startParts[0]),
        int.parse(startParts[1]),
      );
      final endDt = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(endParts[0]),
        int.parse(endParts[1]),
      );
      return _ShiftSlot(
        postId: post.id!,
        startTime: startDt,
        endTime: endDt,
        requiredPersonnel: slot.requiredPersonnel,
        isDayShift: startDt.hour >= 6 && endDt.hour <= 22,
        isRequired: post.isRequired,
        saturdayBonusMultiplier: saturdayBonusMultiplier,
        sundayBonusMultiplier: sundayBonusMultiplier,
      );
    }).toList();
  }

  int _parseHour(String timeStr) {
    final parts = timeStr.split(':');
    return int.tryParse(parts[0]) ?? 6;
  }

  String _fmtHm(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  _FillResult _fillSlot({
    required _ShiftSlot slot,
    required Post? post,
    required List<Personnel> personnel,
    required SchedulingRules rules,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
    required List<Schedule> assignedSchedules,
    required Map<int, List<_ShiftSlot>> assignedPersonnel,
    required List<Schedule> recentSchedules,
    Set<int> groupExcludedIds = const {},
  }) {
    final warnings = <String>[];
    var level = SchedulingLevel.greedy;

    final candidates = _getAvailableCandidates(
      slot: slot,
      post: post,
      personnel: personnel,
      rules: rules,
      dayScores: dayScores,
      nightScores: nightScores,
      assignedPersonnel: assignedPersonnel,
      recentSchedules: recentSchedules,
      groupExcludedIds: groupExcludedIds,
    );

    if (candidates.length < slot.requiredPersonnel) {
      final moreCandidates = _getAvailableCandidates(
        slot: slot,
        post: post,
        personnel: personnel,
        rules: rules,
        dayScores: dayScores,
        nightScores: nightScores,
        assignedPersonnel: assignedPersonnel,
        recentSchedules: recentSchedules,
        relaxConstraints: true,
        groupExcludedIds: groupExcludedIds,
      );

      if (moreCandidates.length >= slot.requiredPersonnel) {
        level = SchedulingLevel.backtracking;
        final selected = moreCandidates.take(slot.requiredPersonnel).toList();
        final schedules = selected.map((c) {
          return Schedule(
            date: slot.date,
            startTime: slot.startTime,
            endTime: slot.endTime,
            postId: slot.postId,
            personnelIds: [c.personnel.id!],
            isDayShift: slot.isDayShift,
            scoreValue: slot.scoreValue,
          );
        }).toList();
        warnings.add(
          '哨位 ${slot.postId} ${slot.startTime.hour}:${slot.startTime.minute.toString().padLeft(2, '0')} 放宽约束后分配',
        );
        return _FillResult(
          schedules: schedules,
          level: level,
          warnings: warnings,
        );
      }

      if (candidates.isEmpty) {
        return _FillResult(
          schedules: const [],
          level: level,
          warnings: warnings,
        );
      }
    }

    final selected = candidates.take(slot.requiredPersonnel).toList();
    final schedules = selected.map((c) {
      return Schedule(
        date: slot.date,
        startTime: slot.startTime,
        endTime: slot.endTime,
        postId: slot.postId,
        personnelIds: [c.personnel.id!],
        isDayShift: slot.isDayShift,
        scoreValue: slot.scoreValue,
      );
    }).toList();

    return _FillResult(
      schedules: schedules,
      level: level,
      warnings: warnings,
    );
  }

  _FillResult _fillSlotExtreme({
    required _ShiftSlot slot,
    required Post? post,
    required List<Personnel> personnel,
    required SchedulingRules rules,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
    required List<Schedule> assignedSchedules,
    required Map<int, List<_ShiftSlot>> assignedPersonnel,
    required List<Schedule> recentSchedules,
  }) {
    final warnings = <String>[];
    final candidateList = <_Candidate>[];

    for (final person in personnel) {
      final currentSlots = assignedPersonnel[person.id] ?? [];
      if (currentSlots.length >= 4) {
        warnings.add('人员 ${person.name} 已达每日上限4班，跳过');
        continue;
      }

      if (person.status != PersonnelStatus.active) continue;

      if (!_canPersonnelWorkAtTime(person, slot.startTime, slot.endTime)) {
        continue;
      }

      if (person.isNewRecruit && !_isRecruitReady(person, slot.date)) {
        continue;
      }

      if (post != null && !_matchesPostRequirements(person, post)) {
        continue;
      }

      final scores = slot.isDayShift ? dayScores : nightScores;
      final priority = (scores[person.id] ?? 0.0) + currentSlots.length * 0.5;

      candidateList.add(_Candidate(personnel: person, priority: priority));
    }

    candidateList.sort((a, b) => a.priority.compareTo(b.priority));

    if (candidateList.isEmpty) {
      return _FillResult(
        schedules: const [],
        warnings: warnings,
        level: SchedulingLevel.extreme,
      );
    }

    final selected =
        candidateList.take(slot.requiredPersonnel).toList();
    final schedules = selected.map((c) {
      return Schedule(
        date: slot.date,
        startTime: slot.startTime,
        endTime: slot.endTime,
        postId: slot.postId,
        personnelIds: [c.personnel.id!],
        isDayShift: slot.isDayShift,
        scoreValue: slot.scoreValue,
      );
    }).toList();

    warnings.add('哨位 ${slot.postId} 使用极限模式分配');
    return _FillResult(
      schedules: schedules,
      level: SchedulingLevel.extreme,
      warnings: warnings,
    );
  }

  List<Schedule> _forceFillSlot({
    required _ShiftSlot slot,
    required Post? post,
    required List<Personnel> personnel,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
  }) {
    final candidates = personnel
        .where((p) => p.status == PersonnelStatus.active)
        .where((p) => post == null || _matchesPostRequirements(p, post))
        .toList();
    candidates.sort((a, b) {
      final scores = slot.isDayShift ? dayScores : nightScores;
      return (scores[a.id] ?? 0.0).compareTo(scores[b.id] ?? 0.0);
    });

    final selected = candidates.take(slot.requiredPersonnel).toList();
    return selected.map((c) {
      return Schedule(
        date: slot.date,
        startTime: slot.startTime,
        endTime: slot.endTime,
        postId: slot.postId,
        personnelIds: [c.id!],
        isDayShift: slot.isDayShift,
        scoreValue: slot.scoreValue,
      );
    }).toList();
  }

  List<_Candidate> _getAvailableCandidates({
    required _ShiftSlot slot,
    required Post? post,
    required List<Personnel> personnel,
    required SchedulingRules rules,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
    required Map<int, List<_ShiftSlot>> assignedPersonnel,
    required List<Schedule> recentSchedules,
    bool relaxConstraints = false,
    Set<int> groupExcludedIds = const {},
  }) {
    final candidates = <_Candidate>[];

    for (final person in personnel) {
      if (person.status != PersonnelStatus.active) continue;

      if (groupExcludedIds.contains(person.id)) continue;

      if (!_canPersonnelWorkAtTime(person, slot.startTime, slot.endTime)) {
        continue;
      }

      final currentSlots = assignedPersonnel[person.id] ?? [];
      if (currentSlots.isNotEmpty && !relaxConstraints) {
        if (rules.avoidConsecutiveShifts &&
            _hasOverlapWithAssigned(person, slot, currentSlots)) {
          continue;
        }
      }

      if (person.isNewRecruit && !_isRecruitReady(person, slot.date)) continue;

      if (!relaxConstraints) {
        if (rules.avoidSameShiftNextDay &&
            _hasSameShiftYesterday(person, slot, recentSchedules)) {
          continue;
        }

        if (rules.avoidOvernightToMorning &&
            _hasOvernightToMorning(person, slot, recentSchedules)) {
          continue;
        }

        final consecutiveDays = _getConsecutiveDays(person.id!, slot.date, recentSchedules);
        if (consecutiveDays >= rules.maxConsecutiveDays) {
          continue;
        }
      }

      if (post != null && !_matchesPostRequirements(person, post)) {
        continue;
      }

      final scores = slot.isDayShift ? dayScores : nightScores;
      final poolAdjustment = _getPoolPriorityAdjustment(person.id!, slot.startTime, slot.endTime);
      final priority = (scores[person.id] ?? 0.0) + poolAdjustment;

      candidates.add(_Candidate(personnel: person, priority: priority));
    }

    candidates.sort((a, b) => a.priority.compareTo(b.priority));
    return candidates;
  }

  @visibleForTesting
  bool matchesPostRequirements(Personnel person, Post post) {
    return _matchesPostRequirements(person, post);
  }

  bool _matchesPostRequirements(Personnel person, Post post) {
    switch (post.matchMode) {
      case PostMatchMode.rank:
        if (post.rankRequirements.isNotEmpty &&
            !post.rankRequirements.contains(person.rank)) {
          return false;
        }
        if (post.positions.isNotEmpty) {
          return _matchesAnyPosition(person, post.positions);
        }
        return true;

      case PostMatchMode.dutyRole:
        if (post.positions.isEmpty) return true;
        if (person.dutyRoles.isEmpty) return false;
        final positionNames = post.positions.map((p) => p.name).toList();
        return person.dutyRoles.any((role) => positionNames.contains(role));
    }
  }

  bool _matchesAnyPosition(Personnel person, List<Position> positions) {
    for (final pos in positions) {
      if (pos.allowedRanks.isEmpty || pos.allowedRanks.contains(person.rank)) {
        return true;
      }
    }
    return false;
  }

  bool _canPersonnelWorkAtTime(
    Personnel person,
    DateTime startTime,
    DateTime endTime,
  ) {
    for (final ut in person.unavailableTimes) {
      if (ut.mode == AvailabilityMode.unavailable) {
        if (_timeRangesOverlap(
          ut.startDatetime,
          ut.endDatetime,
          startTime,
          endTime,
        )) {
          return false;
        }
      }
      if (ut.mode == AvailabilityMode.availableOnly) {
        if (!_isWithinRange(ut.startDatetime, ut.endDatetime, startTime) ||
            !_isWithinRange(ut.startDatetime, ut.endDatetime, endTime)) {
          return false;
        }
      }
    }
    return true;
  }

  bool _isRecruitReady(Personnel person, DateTime date) {
    if (!person.isNewRecruit) return true;
    if (person.recruitJoinDate == null) return true;
    final daysSinceJoin = date.difference(person.recruitJoinDate!).inDays;
    final graceDays = person.recruitGraceDays ?? 0;
    return daysSinceJoin > graceDays;
  }

  bool _hasOverlapWithAssigned(
    Personnel person,
    _ShiftSlot slot,
    List<_ShiftSlot> assignedSlots,
  ) {
    for (final assigned in assignedSlots) {
      if (_timeRangesOverlap(
        assigned.startTime,
        assigned.endTime,
        slot.startTime,
        slot.endTime,
      )) {
        return true;
      }
    }
    return false;
  }

  bool _hasSameShiftYesterday(
    Personnel person,
    _ShiftSlot slot,
    List<Schedule> recentSchedules,
  ) {
    final yesterday =
        slot.date.subtract(const Duration(days: 1));
    for (final s in recentSchedules) {
      if (s.personnelIds.contains(person.id) &&
          s.date.year == yesterday.year &&
          s.date.month == yesterday.month &&
          s.date.day == yesterday.day &&
          s.postId == slot.postId) {
        return true;
      }
    }
    return false;
  }

  bool _hasOvernightToMorning(
    Personnel person,
    _ShiftSlot slot,
    List<Schedule> recentSchedules,
  ) {
    if (slot.startTime.hour >= 6) {
      final yesterday =
          slot.date.subtract(const Duration(days: 1));
      for (final s in recentSchedules) {
        if (s.personnelIds.contains(person.id) &&
            s.date.year == yesterday.year &&
            s.date.month == yesterday.month &&
            s.date.day == yesterday.day &&
            !s.isDayShift &&
            s.endTime.hour > 22) {
          return true;
        }
      }
    }
    return false;
  }

  bool _timeRangesOverlap(
    DateTime start1,
    DateTime end1,
    DateTime start2,
    DateTime end2,
  ) {
    return start1.isBefore(end2) && start2.isBefore(end1);
  }

  bool _isWithinRange(
    DateTime rangeStart,
    DateTime rangeEnd,
    DateTime point,
  ) {
    return !point.isBefore(rangeStart) && !point.isAfter(rangeEnd);
  }

  int _getConsecutiveDays(int personnelId, DateTime date, List<Schedule> recentSchedules) {
    int count = 0;
    var checkDate = date.subtract(const Duration(days: 1));

    while (true) {
      final hasSchedule = recentSchedules.any((s) =>
          s.personnelIds.contains(personnelId) &&
          s.date.year == checkDate.year &&
          s.date.month == checkDate.month &&
          s.date.day == checkDate.day);

      if (!hasSchedule) break;

      count++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return count;
  }

  void _computeDailyPoolSelections(DateTime date, List<Personnel> personnel) {
    _activePoolPersonnel = {};
    for (final pool in _pools) {
      final poolId = pool.id;
      if (poolId == null) continue;
      if (pool.startDate != null && date.isBefore(pool.startDate!)) continue;
      if (pool.endDate != null && date.isAfter(pool.endDate!)) continue;

      final candidates = pool.personnelIds
          .where((sid) => personnel.any((p) => p.id == sid))
          .toList();
      if (candidates.length < pool.dailyCount) continue;

      candidates.sort((a, b) =>
          (_poolSelectionCounts[poolId]?[a] ?? 0)
              .compareTo(_poolSelectionCounts[poolId]?[b] ?? 0));

      _poolSelectionCounts[poolId] ??= {};
      final selected = candidates.take(pool.dailyCount).toList();
      for (final sid in selected) {
        _poolSelectionCounts[poolId]![sid] =
            (_poolSelectionCounts[poolId]![sid] ?? 0) + 1;
        _activePoolPersonnel[sid] = pool.timeRanges;
      }
    }
  }

  double _getPoolPriorityAdjustment(int personnelId, DateTime startTime, DateTime endTime) {
    final poolRanges = _activePoolPersonnel[personnelId];
    if (poolRanges == null) return 0.0;

    final startMin = startTime.hour * 60 + startTime.minute;
    final endMin = endTime.hour * 60 + endTime.minute;

    for (final range in poolRanges) {
      final rangeStart = _parseTimeString(range.startTime);
      final rangeEnd = _parseTimeString(range.endTime);
      if (_timeRangesOverlapMinutes(startMin, endMin, rangeStart, rangeEnd)) {
        return -3.0;
      }
    }
    return 0.0;
  }

  int _parseTimeString(String timeStr) {
    final parts = timeStr.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return hour * 60 + minute;
  }

  bool _timeRangesOverlapMinutes(int s1, int e1, int s2, int e2) {
    if (e2 < s2) e2 += 24 * 60;
    if (e1 < s1) e1 += 24 * 60;
    return s1 < e2 && s2 < e1;
  }

  List<List<Personnel>> _getCandidateCombinations({
    required _ShiftSlot slot,
    required Post? post,
    required List<Personnel> personnel,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
    required Set<int> excludedIds,
    int maxCombinations = 10,
  }) {
    final candidates = <_Candidate>[];
    final scores = slot.isDayShift ? dayScores : nightScores;

    for (final person in personnel) {
      if (person.status != PersonnelStatus.active) continue;
      if (excludedIds.contains(person.id)) continue;
      if (!_canPersonnelWorkAtTime(person, slot.startTime, slot.endTime)) {
        continue;
      }
      if (person.isNewRecruit && !_isRecruitReady(person, slot.date)) {
        continue;
      }
      if (post != null && !_matchesPostRequirements(person, post)) continue;

      final priority = scores[person.id] ?? 0.0;
      candidates.add(_Candidate(personnel: person, priority: priority));
    }

    candidates.sort((a, b) => a.priority.compareTo(b.priority));

    if (candidates.length < slot.requiredPersonnel) return [];

    final combinations = <List<Personnel>>[];
    _enumerateCombinations(
      candidates: candidates.map((c) => c.personnel).toList(),
      requiredCount: slot.requiredPersonnel,
      currentIndex: 0,
      currentCombination: [],
      result: combinations,
      maxCombinations: maxCombinations,
    );

    return combinations;
  }

  void _enumerateCombinations({
    required List<Personnel> candidates,
    required int requiredCount,
    required int currentIndex,
    required List<Personnel> currentCombination,
    required List<List<Personnel>> result,
    required int maxCombinations,
  }) {
    if (result.length >= maxCombinations) return;
    if (currentCombination.length == requiredCount) {
      result.add(List.from(currentCombination));
      return;
    }
    if (currentIndex >= candidates.length) return;

    final remaining = candidates.length - currentIndex;
    final needed = requiredCount - currentCombination.length;
    if (remaining < needed) return;

    currentCombination.add(candidates[currentIndex]);
    _enumerateCombinations(
      candidates: candidates,
      requiredCount: requiredCount,
      currentIndex: currentIndex + 1,
      currentCombination: currentCombination,
      result: result,
      maxCombinations: maxCombinations,
    );
    currentCombination.removeLast();

    _enumerateCombinations(
      candidates: candidates,
      requiredCount: requiredCount,
      currentIndex: currentIndex + 1,
      currentCombination: currentCombination,
      result: result,
      maxCombinations: maxCombinations,
    );
  }

  _BacktrackResult _scheduleGroupWithBacktracking({
    required List<_ShiftSlot> slots,
    required Map<int, Post> postsById,
    required List<Personnel> activePersonnel,
    required Map<int, double> dayScores,
    required Map<int, double> nightScores,
    required Map<int, List<_ShiftSlot>> assignedPersonnel,
  }) {
    final precomputed = <_ShiftSlot, List<List<Personnel>>>{};

    for (final slot in slots) {
      final post = postsById[slot.postId];
      final combinations = _getCandidateCombinations(
        slot: slot,
        post: post,
        personnel: activePersonnel,
        dayScores: dayScores,
        nightScores: nightScores,
        excludedIds: const {},
      );
      precomputed[slot] = combinations;
    }

    final resultSchedules = <Schedule>[];
    final usedIds = <int>{};

    final success = _backtrackSearch(
      slotIndex: 0,
      slots: slots,
      precomputed: precomputed,
      postsById: postsById,
      usedIds: usedIds,
      resultSchedules: resultSchedules,
    );

    if (success) {
      return _BacktrackResult(success: true, schedules: resultSchedules);
    }

    return _BacktrackResult(success: false, schedules: const []);
  }

  bool _backtrackSearch({
    required int slotIndex,
    required List<_ShiftSlot> slots,
    required Map<_ShiftSlot, List<List<Personnel>>> precomputed,
    required Map<int, Post> postsById,
    required Set<int> usedIds,
    required List<Schedule> resultSchedules,
  }) {
    if (slotIndex >= slots.length) return true;

    final slot = slots[slotIndex];
    final combinations = precomputed[slot] ?? [];

    for (final group in combinations) {
      final gIds = group.map((p) => p.id!).toSet();
      if (gIds.any((id) => usedIds.contains(id))) continue;

      usedIds.addAll(gIds);

      final schedule = Schedule(
        date: slot.date,
        startTime: slot.startTime,
        endTime: slot.endTime,
        postId: slot.postId,
        personnelIds: group.map((p) => p.id!).toList(),
        isDayShift: slot.isDayShift,
        scoreValue: slot.scoreValue,
      );
      resultSchedules.add(schedule);

      if (_backtrackSearch(
        slotIndex: slotIndex + 1,
        slots: slots,
        precomputed: precomputed,
        postsById: postsById,
        usedIds: usedIds,
        resultSchedules: resultSchedules,
      )) {
        return true;
      }

      usedIds.removeAll(gIds);
      resultSchedules.removeLast();
    }

    return false;
  }
}

class _Candidate {
  final Personnel personnel;
  final double priority;

  const _Candidate({required this.personnel, required this.priority});
}

class _FillResult {
  final List<Schedule> schedules;
  final SchedulingLevel level;
  final List<String> warnings;

  const _FillResult({
    required this.schedules,
    this.level = SchedulingLevel.greedy,
    this.warnings = const [],
  });
}

class _BacktrackResult {
  final bool success;
  final List<Schedule> schedules;

  const _BacktrackResult({required this.success, required this.schedules});
}
