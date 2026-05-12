import 'package:flutter/foundation.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/personnel.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/scheduling_rules.dart';
import '../../domain/repositories/personnel_repository.dart';
import '../../domain/repositories/post_repository.dart';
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

  const _ShiftSlot({
    required this.postId,
    required this.startTime,
    required this.endTime,
    required this.requiredPersonnel,
    required this.isDayShift,
    this.isRequired = true,
  });

  DateTime get date {
    return DateTime(startTime.year, startTime.month, startTime.day);
  }

  double get scoreValue {
    if (!isDayShift) {
      final hasDawn =
          startTime.hour < 6 || (startTime.hour == 6 && startTime.minute == 0);
      return hasDawn ? 3.25 : 2.5;
    }
    final hasLunch = startTime.hour >= 11 &&
        startTime.hour < 14 &&
        endTime.hour >= 11 &&
        endTime.hour <= 18;
    return hasLunch ? 1.5 : 1.0;
  }
}

class SchedulingServiceImpl implements SchedulingService {
  final PersonnelRepository _personnelRepo;
  final PostRepository _postRepo;
  final ScheduleRepository _scheduleRepo;
  final RulesRepository _rulesRepo;
  final FairnessCalculator _calculator;
  final ConflictDetector _conflictDetector;

  SchedulingServiceImpl({
    required PersonnelRepository personnelRepo,
    required PostRepository postRepo,
    required ScheduleRepository scheduleRepo,
    required RulesRepository rulesRepo,
    required ConflictDetector conflictDetector,
    FairnessCalculator? calculator,
  })  : _personnelRepo = personnelRepo,
        _postRepo = postRepo,
        _scheduleRepo = scheduleRepo,
        _rulesRepo = rulesRepo,
        _conflictDetector = conflictDetector,
        _calculator = calculator ?? const FairnessCalculator();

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

    final postsById = {for (final p in posts.where((p) => p.id != null)) p.id!: p};
    final shifts = _generateShiftSlots(date, targetPosts);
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
    );
  }

  List<_ShiftSlot> _generateShiftSlots(DateTime date, List<Post> posts) {
    final slots = <_ShiftSlot>[];

    for (final post in posts) {
      switch (post.shiftConfigMode) {
        case ShiftConfigMode.evenDistribution:
          slots.addAll(_generateEvenSlots(date, post));
          break;
        case ShiftConfigMode.custom:
          slots.addAll(_generateCustomSlots(date, post));
          break;
        case ShiftConfigMode.manual:
          break;
      }
    }

    return slots;
  }

  List<_ShiftSlot> _generateEvenSlots(DateTime date, Post post) {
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
      ));
    }
    return slots;
  }

  List<_ShiftSlot> _generateCustomSlots(DateTime date, Post post) {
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
      }

      if (post != null && !_matchesPostRequirements(person, post)) {
        continue;
      }

      final scores = slot.isDayShift ? dayScores : nightScores;
      final priority = (scores[person.id] ?? 0.0);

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
