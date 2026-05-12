import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/data/services/scheduling_service_impl.dart';
import 'package:schedule_system_plus/domain/entities/conflict_result.dart';
import 'package:schedule_system_plus/domain/entities/enums.dart';
import 'package:schedule_system_plus/domain/entities/personnel.dart';
import 'package:schedule_system_plus/domain/entities/post.dart';
import 'package:schedule_system_plus/domain/entities/schedule.dart';
import 'package:schedule_system_plus/domain/entities/scheduling_rules.dart';
import 'package:schedule_system_plus/domain/repositories/personnel_repository.dart';
import 'package:schedule_system_plus/domain/repositories/post_repository.dart';
import 'package:schedule_system_plus/domain/repositories/rules_repository.dart';
import 'package:schedule_system_plus/domain/repositories/schedule_repository.dart';
import 'package:schedule_system_plus/domain/services/conflict_detector.dart';

final _testToday = DateTime(2026, 5, 10);

Personnel _makeActivePerson(int id, {String name = '测试'}) {
  return Personnel(
    id: id,
    name: '$name$id',
    rank: '列兵',
    squad: '1中队',
    platoon: '1排',
    status: PersonnelStatus.active,
  );
}

class _FakePersonnelRepo implements PersonnelRepository {
  final List<Personnel> all;
  _FakePersonnelRepo(this.all);

  @override
  Future<List<Personnel>> getActive() async =>
      all.where((p) => p.status == PersonnelStatus.active).toList();
  @override
  Future<List<Personnel>> getAll({String? squad, String? platoon, String? query}) async => all;
  @override
  Future<Personnel?> getById(int id) async => null;
  @override
  Future<Personnel> create(Personnel p) async => p;
  @override
  Future<Personnel> update(Personnel p) async => p;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<List<Personnel>> getAvailable({required DateTime date, required DateTime startTime, required DateTime endTime}) async => all;
}

class _FakePostRepo implements PostRepository {
  final List<Post> posts;
  _FakePostRepo(this.posts);

  @override
  Future<List<Post>> getAll() async => posts;
  @override
  Future<Post?> getById(int id) async => posts.cast<Post?>().firstWhere((p) => p?.id == id, orElse: () => null);
  @override
  Future<Post> create(Post p) async => p;
  @override
  Future<Post> update(Post p) async => p;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<List<Post>> getRequired() async => [];
  @override
  Future<List<String>> getAllPositionNames() async => [];
}

class _FakeScheduleRepo implements ScheduleRepository {
  final List<Schedule> stored = [];

  @override
  Future<Schedule?> getById(int id) async => null;
  @override
  Future<List<Schedule>> getByDate(DateTime date) async => [];
  @override
  Future<List<Schedule>> getByDateRange(DateTime start, DateTime end) async => stored;
  @override
  Future<List<Schedule>> getByPostId(int postId, DateTime date) async => [];
  @override
  Future<Schedule> create(Schedule s) async => s;
  @override
  Future<List<Schedule>> createBatch(List<Schedule> schedules) async {
    stored.addAll(schedules);
    return schedules;
  }
  @override
  Future<Schedule> update(Schedule s) async => s;
  @override
  Future<void> delete(int id) async {}
  @override
  Future<void> deleteByDate(DateTime date) async {}
  @override
  Future<List<Schedule>> getByPersonnelId(int personnelId, DateTime start, DateTime end) async => [];
}

class _FakeRulesRepo implements RulesRepository {
  final SchedulingRules rules;
  _FakeRulesRepo(this.rules);

  @override
  Future<SchedulingRules?> get() async => rules;
  @override
  Future<SchedulingRules> save(SchedulingRules r) async => r;
  @override
  Future<SchedulingRules> reset() async => rules;
}

class _FakeConflictDetector implements ConflictDetector {
  @override Future<void> preloadDaySchedules(DateTime date, List<int> personnelIds) async {}
  @override void addDaySchedule(Schedule schedule) {}
  @override void clearDayCache(DateTime date) {}
  @override void clearAllCache() {}
  @override Future<bool> hasUnavailableTimeConflict(Personnel p, DateTime s, DateTime e) async => false;
  @override Future<bool> exceedsMaxShiftsPerDay(Personnel p, DateTime d, SchedulingRules r) async => false;
  @override Future<bool> hasInsufficientRest(Personnel p, DateTime s, SchedulingRules r) async => false;
  @override bool meetsRankRequirement(Personnel p, Post post, {int? positionIndex}) => true;
  @override bool meetsDutyRoleRequirement(Personnel p, Position pos) => true;
  @override Future<ConflictResult> detectAll({required Personnel person, required Post post, required DateTime scheduleStart, required DateTime scheduleEnd, required DateTime date, required SchedulingRules rules}) async => ConflictResult.noConflict();
  @override bool hasConsecutiveShiftConflict({required int personnelId, required DateTime startTime, required DateTime endTime, required Map<int, List<ShiftSlotInfo>> assignedPersonnel}) => false;
  @override bool hasSameShiftYesterday({required int personnelId, required int postId, required DateTime date, required List<Schedule> recentSchedules}) => false;
  @override bool hasOvernightToMorningConflict({required int personnelId, required DateTime scheduleStart, required List<Schedule> recentSchedules}) => false;
}

SchedulingServiceImpl _createService({
  required List<Personnel> personnel,
  required List<Post> posts,
  SchedulingRules? rules,
  _FakeScheduleRepo? scheduleRepo,
}) {
  return SchedulingServiceImpl(
    personnelRepo: _FakePersonnelRepo(personnel),
    postRepo: _FakePostRepo(posts),
    scheduleRepo: scheduleRepo ?? _FakeScheduleRepo(),
    rulesRepo: _FakeRulesRepo(rules ?? SchedulingRules()),
    conflictDetector: _FakeConflictDetector(),
  );
}

void main() {
  group('autoSchedule', () {
    test('produces daily summaries for each day in range', () async {
      final startDate = DateTime(2026, 5, 10);
      final endDate = DateTime(2026, 5, 12);

      final activePersonnel = List.generate(5, (i) => _makeActivePerson(i + 1));
      final posts = [
        Post(id: 1, name: '哨位A', requiredPersonnel: 1, shiftConfigMode: ShiftConfigMode.evenDistribution),
      ];

      final service = _createService(personnel: activePersonnel, posts: posts);
      final result = await service.autoSchedule(
        startDate: startDate,
        endDate: endDate,
        postIds: [1],
      );

      expect(result.dailySummaries.length, 3);
      expect(result.totalSchedules, greaterThan(0));
      expect(result.elapsedTime, isNot(Duration.zero));
    });

    test('returns empty for invalid postIds', () async {
      final activePersonnel = [_makeActivePerson(1)];
      final posts = <Post>[];

      final service = _createService(personnel: activePersonnel, posts: posts);
      final result = await service.autoSchedule(
        startDate: DateTime(2026, 5, 10),
        endDate: DateTime(2026, 5, 10),
        postIds: [999],
      );

      expect(result.dailySummaries.length, 1);
      expect(result.totalSchedules, 0);
    });

    test('endDate before startDate produces empty result', () async {
      final activePersonnel = [_makeActivePerson(1)];
      final posts = [
        Post(id: 1, name: '哨位A', requiredPersonnel: 1, shiftConfigMode: ShiftConfigMode.evenDistribution),
      ];

      final service = _createService(personnel: activePersonnel, posts: posts);
      final result = await service.autoSchedule(
        startDate: DateTime(2026, 5, 12),
        endDate: DateTime(2026, 5, 10),
        postIds: [1],
      );

      expect(result.dailySummaries, isEmpty);
      expect(result.totalSchedules, 0);
    });

    test('single day is equivalent to generateSchedule', () async {
      final activePersonnel = List.generate(5, (i) => _makeActivePerson(i + 1));
      final posts = [
        Post(id: 1, name: '哨位A', requiredPersonnel: 1, shiftConfigMode: ShiftConfigMode.evenDistribution),
      ];
      final date = DateTime(2026, 5, 10);

      final service = _createService(personnel: activePersonnel, posts: posts);
      final dayResult = await service.generateSchedule(date: date, postIds: [1]);
      final autoResult = await service.autoSchedule(startDate: date, endDate: date, postIds: [1]);

      expect(autoResult.totalSchedules, dayResult.schedules.length);
    });
  });

  group('getFairnessAlerts', () {
    test('returns empty when no scores exceed threshold', () async {
      final personnel = [
        _makeActivePerson(1),
        _makeActivePerson(2),
      ];
      final posts = <Post>[];

      final service = _createService(
        personnel: personnel,
        posts: posts,
        rules: SchedulingRules(fairnessAlertThreshold: 100.0),
      );

      final alerts = await service.getFairnessAlerts();
      expect(alerts, isEmpty);
    });

    test('returns alerts for personnel exceeding threshold', () async {
      final personnel = [
        _makeActivePerson(1),
        _makeActivePerson(2),
      ];
      final scheduleRepo = _FakeScheduleRepo();
      final today = _testToday;

      // 给人员1大量排班，让其积分超阈值
      for (var d = 0; d < 5; d++) {
        scheduleRepo.stored.add(Schedule(
          id: 100 + d,
          date: today.subtract(Duration(days: d)),
          startTime: DateTime(2026, 5, 10, 8, 0),
          endTime: DateTime(2026, 5, 10, 12, 0),
          postId: 1,
          personnelIds: [1],
          isDayShift: true,
          scoreValue: 3.0,
        ));
      }

      final service = _createService(
        personnel: personnel,
        posts: [],
        rules: SchedulingRules(fairnessAlertThreshold: 1.5),
        scheduleRepo: scheduleRepo,
      );

      final alerts = await service.getFairnessAlerts();
      expect(alerts.isNotEmpty, isTrue);
      expect(alerts.any((a) => a.personnelId == 1), isTrue);
      expect(alerts.any((a) => a.personnelId == 2), isFalse);
    });

    test('FairnessAlert contains correct score information', () async {
      final personnel = [_makeActivePerson(1)];
      final scheduleRepo = _FakeScheduleRepo();
      final today = _testToday;

      scheduleRepo.stored.add(Schedule(
        id: 1,
        date: today,
        startTime: DateTime(2026, 5, 10, 22, 0),
        endTime: DateTime(2026, 5, 11, 6, 0),
        postId: 2,
        personnelIds: [1],
        isDayShift: false,
        scoreValue: 2.0,
      ));

      final service = _createService(
        personnel: personnel,
        posts: [],
        rules: SchedulingRules(fairnessAlertThreshold: 0.5),
        scheduleRepo: scheduleRepo,
      );

      final alerts = await service.getFairnessAlerts();
      expect(alerts.length, 1);
      expect(alerts.first.personnelId, 1);
      expect(alerts.first.personnelName, '测试1');
      expect(alerts.first.nightScore, greaterThan(0));
      expect(alerts.first.threshold, 0.5);
    });
  });
}
